// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {FHE, ebool, euint8, euint16, externalEuint8} from "@fhevm/solidity/lib/FHE.sol";
import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";

/// @title Sealed Moves — confidential rock-paper-scissors on FHEVM
/// @notice Two players submit moves as encrypted values. The contract compares
///         ciphertexts and marks ONLY the result (0=draw, 1=player1, 2=player2)
///         as publicly decryptable. Moves are never granted to anyone — not the
///         opponent, not spectators, not even after the game ends. There is no
///         commit/reveal phase and no moment where a move exists in plaintext
///         on-chain, which is impossible on a transparent chain.
/// @dev Moves: 0=rock, 1=paper, 2=scissors. Any encrypted input is normalised
///      with `rem 3` inside the ciphertext, so out-of-range inputs cannot cheat
///      and no branch ever depends on encrypted data.
contract SealedMoves is ZamaEthereumConfig {
    enum State {
        Open, // created, waiting for player 2
        Active, // both players in, collecting encrypted moves
        Resolved, // both moves in, encrypted result is publicly decryptable
        Settled, // result proof verified on-chain, scoreboard updated
        Cancelled
    }

    struct Game {
        address player1;
        address player2; // address(0) in solo-vs-house games
        State state;
        bool vsHouse;
        bool move1In;
        bool move2In;
        uint64 deadline;
        euint8 move1; // ciphertext handle only; never ACL-granted to any user
        euint8 move2;
        euint8 result; // 0 draw, 1 player1 wins, 2 player2/house wins
        uint8 clearResult; // filled by settle() after KMS proof verification
    }

    uint64 public constant MOVE_WINDOW = 1 days;

    Game[] private _games;

    mapping(address => uint256) public wins;
    mapping(address => uint256) public losses;
    mapping(address => uint256) public draws;
    uint256 public totalGames;

    event GameCreated(uint256 indexed gameId, address indexed player1, bool vsHouse);
    event GameJoined(uint256 indexed gameId, address indexed player2);
    event MoveSubmitted(uint256 indexed gameId, address indexed player);
    event GameResolved(uint256 indexed gameId, bytes32 resultHandle);
    event GameSettled(uint256 indexed gameId, uint8 clearResult);
    event GameCancelled(uint256 indexed gameId);

    error BadState();
    error NotPlayer();
    error AlreadyMoved();
    error DeadlinePassed();
    error DeadlineNotReached();
    error SelfJoin();

    // ------------------------------------------------------------------ PvP

    /// @notice Create a 2-player game. Share the gameId with your opponent.
    function createGame() external returns (uint256 gameId) {
        gameId = _games.length;
        _games.push();
        Game storage g = _games[gameId];
        g.player1 = msg.sender;
        g.state = State.Open;
        g.deadline = uint64(block.timestamp) + MOVE_WINDOW;
        totalGames++;
        emit GameCreated(gameId, msg.sender, false);
    }

    function joinGame(uint256 gameId) external {
        Game storage g = _games[gameId];
        if (g.state != State.Open) revert BadState();
        if (msg.sender == g.player1) revert SelfJoin();
        if (block.timestamp > g.deadline) revert DeadlinePassed();
        g.player2 = msg.sender;
        g.state = State.Active;
        g.deadline = uint64(block.timestamp) + MOVE_WINDOW;
        emit GameJoined(gameId, msg.sender);
    }

    /// @notice Submit your encrypted move (0 rock, 1 paper, 2 scissors).
    /// @param encMove external encrypted euint8, encrypted for this contract
    /// @param inputProof ZK proof of knowledge from the relayer SDK
    function submitMove(uint256 gameId, externalEuint8 encMove, bytes calldata inputProof) external {
        Game storage g = _games[gameId];
        if (g.state != State.Active) revert BadState();
        if (block.timestamp > g.deadline) revert DeadlinePassed();

        bool isP1 = msg.sender == g.player1;
        if (!isP1 && msg.sender != g.player2) revert NotPlayer();
        if (isP1 && g.move1In) revert AlreadyMoved();
        if (!isP1 && g.move2In) revert AlreadyMoved();

        euint8 move = FHE.rem(FHE.fromExternal(encMove, inputProof), 3);
        FHE.allowThis(move); // contract only — deliberately no FHE.allow(move, anyone)

        if (isP1) {
            g.move1 = move;
            g.move1In = true;
        } else {
            g.move2 = move;
            g.move2In = true;
        }
        emit MoveSubmitted(gameId, msg.sender);

        if (g.move1In && g.move2In) _resolve(gameId, g);
    }

    // ------------------------------------------------------------- vs House

    /// @notice Solo mode: your encrypted move vs an encrypted random house move.
    /// @dev House move = FHE.randEuint16() % 3, generated inside the ciphertext
    ///      domain. Nobody — including the contract deployer — can know or bias
    ///      it before the result decrypts (modulo bias < 1/20000, documented).
    ///      The whole game resolves in one transaction.
    function playVsHouse(externalEuint8 encMove, bytes calldata inputProof) external returns (uint256 gameId) {
        gameId = _games.length;
        _games.push();
        Game storage g = _games[gameId];
        g.player1 = msg.sender;
        g.vsHouse = true;
        g.deadline = uint64(block.timestamp) + MOVE_WINDOW;
        totalGames++;
        emit GameCreated(gameId, msg.sender, true);

        g.move1 = FHE.rem(FHE.fromExternal(encMove, inputProof), 3);
        FHE.allowThis(g.move1);
        g.move1In = true;

        g.move2 = FHE.asEuint8(FHE.rem(FHE.randEuint16(), 3));
        FHE.allowThis(g.move2);
        g.move2In = true;

        _resolve(gameId, g);
    }

    // ------------------------------------------------------------ resolving

    /// @dev diff = (move1 + 3 - move2) % 3 → 0 draw, 1 move1 wins, 2 move2 wins
    ///      (rock=0, paper=1, scissors=2: paper-rock=1, scissors-paper=1,
    ///      rock-scissors wraps to 1). Pure ciphertext arithmetic + select;
    ///      the contract never branches on a plaintext move.
    function _resolve(uint256 gameId, Game storage g) internal {
        euint8 diff = FHE.rem(FHE.sub(FHE.add(g.move1, 3), g.move2), 3);
        ebool isDraw = FHE.eq(diff, 0);
        ebool p1Wins = FHE.eq(diff, 1);
        euint8 result = FHE.select(isDraw, FHE.asEuint8(0), FHE.select(p1Wins, FHE.asEuint8(1), FHE.asEuint8(2)));

        g.result = result;
        FHE.allowThis(result);
        FHE.makePubliclyDecryptable(result); // ONLY the result ever decrypts
        g.state = State.Resolved;
        emit GameResolved(gameId, euint8.unwrap(result));
    }

    /// @notice Record the decrypted result on-chain. Anyone may call this with
    ///         the KMS-signed cleartext + proof from public decryption; the
    ///         contract verifies the proof against the stored result handle, so
    ///         a fake result cannot be settled. Updates the public scoreboard.
    function settle(uint256 gameId, bytes memory abiEncodedCleartexts, bytes memory decryptionProof) external {
        Game storage g = _games[gameId];
        if (g.state != State.Resolved) revert BadState();

        bytes32[] memory handles = new bytes32[](1);
        handles[0] = euint8.unwrap(g.result);
        FHE.checkSignatures(handles, abiEncodedCleartexts, decryptionProof);

        uint8 clear = uint8(abi.decode(abiEncodedCleartexts, (uint256)));
        g.clearResult = clear;
        g.state = State.Settled;

        if (clear == 0) {
            draws[g.player1]++;
            if (!g.vsHouse) draws[g.player2]++;
        } else if (clear == 1) {
            wins[g.player1]++;
            if (!g.vsHouse) losses[g.player2]++;
        } else {
            losses[g.player1]++;
            if (!g.vsHouse) wins[g.player2]++;
        }
        emit GameSettled(gameId, clear);
    }

    /// @notice Cancel an unfinished game after its deadline (opponent never
    ///         joined / never moved). No result, no score change.
    function cancelExpired(uint256 gameId) external {
        Game storage g = _games[gameId];
        if (g.state != State.Open && g.state != State.Active) revert BadState();
        if (block.timestamp <= g.deadline) revert DeadlineNotReached();
        g.state = State.Cancelled;
        emit GameCancelled(gameId);
    }

    // ---------------------------------------------------------------- views

    function gameCount() external view returns (uint256) {
        return _games.length;
    }

    /// @notice Public game metadata. Note what is NOT here: the moves.
    ///         Only handles exist on-chain, and they are ACL-locked forever.
    function getGame(
        uint256 gameId
    )
        external
        view
        returns (
            address player1,
            address player2,
            State state,
            bool vsHouse,
            bool move1In,
            bool move2In,
            uint64 deadline,
            bytes32 resultHandle,
            uint8 clearResult
        )
    {
        Game storage g = _games[gameId];
        return (
            g.player1,
            g.player2,
            g.state,
            g.vsHouse,
            g.move1In,
            g.move2In,
            g.deadline,
            euint8.unwrap(g.result),
            g.clearResult
        );
    }
}
