# Sealed Moves 🔒✂️

**Confidential rock-paper-scissors on Zama FHEVM (Sepolia).** Two players submit moves as
FHE ciphertexts, the contract compares them *while encrypted*, and only the result —
win / lose / draw — ever decrypts. The moves themselves are never revealed to anyone,
ever. That is a game that cannot exist on a transparent chain.

Built for the **Zama Developer Program, Mainnet Season 5 — Confidential Gaming**.

- 🎮 Live demo: https://wenwijaya.github.io/sealed-moves/
- 📜 Contract: `fhevm-hardhat/contracts/SealedMoves.sol` (from the official
  [fhevm-hardhat-template](https://github.com/zama-ai/fhevm-hardhat-template))
- 🧪 Tests: `fhevm-hardhat/test/SealedMoves.ts` — 6 passing (mock FHEVM), incl. all 9 move combinations

## Why confidentiality is load-bearing

On a transparent chain, rock-paper-scissors is broken: the second player reads the first
player's move from the mempool / block and always wins. The usual workaround,
commit–reveal, has two flaws:

1. **Both moves become public at reveal** — your strategy history is fully exposed.
2. **The loser can refuse to reveal**, stalling the game (griefing / selective abort).

Sealed Moves removes the reveal phase entirely:

- Moves are encrypted **in the player's browser** (Zama relayer SDK, `add8` + input proof)
  and submitted as `externalEuint8` ciphertext handles.
- The contract stores them with `FHE.allowThis(...)` only — **no `FHE.allow(move, anyone)`**,
  so neither the opponent, nor spectators, nor the deployer can ever decrypt a move.
- Resolution is pure ciphertext arithmetic (see below); the contract never branches on a
  plaintext move.
- Only the **result handle** is marked `FHE.makePubliclyDecryptable(...)`. Anyone can
  decrypt it through the KMS, and `settle()` verifies the KMS signature on-chain
  (`FHE.checkSignatures`) before updating the public scoreboard — a fake result reverts.

## How resolution works (no plaintext, no branching)

Moves: `0 = rock, 1 = paper, 2 = scissors`. Any encrypted input is first normalised
inside the ciphertext with `FHE.rem(move, 3)`, so out-of-range inputs can't cheat.

```
diff   = (move1 + 3 − move2) mod 3        // all FHE ops on euint8
result = select(diff == 0, 0,             // draw
         select(diff == 1, 1, 2))         // 1 = player1 wins, 2 = player2 wins
```

(Paper−rock = 1, scissors−paper = 1, rock−scissors wraps to 1.)

## Game modes

| Mode | How |
|---|---|
| **2-Player (PvP)** | `createGame()` → share the game ID → opponent `joinGame(id)` → both `submitMove(id, encMove, proof)` in any order → result decryptable → anyone `settle(...)`. 24h deadline; `cancelExpired(id)` cleans up stalled games. |
| **Vs House (solo)** | `playVsHouse(encMove, proof)` in one transaction. The house move is `FHE.randEuint16() % 3` — encrypted randomness generated inside the ciphertext domain. Nobody (including the deployer) can know or bias it before the result decrypts. Modulo bias < 1/20,000, documented in code. |
| **Practice** | Local in-browser simulation in the demo UI, clearly labelled. No chain involved — just for trying the UX instantly. |

## Fairness & randomness

- **PvP fairness** comes from FHE itself: moves are ciphertext before either player can
  react, there is no reveal to withhold, and the result is computed by the coprocessor
  over ciphertexts — neither player nor the deployer can influence it after submitting.
- **House randomness** uses FHEVM's encrypted RNG (`FHE.randEuint16`), not blockhash /
  timestamp, so it can't be predicted or miner-biased.
- **Result integrity**: settlement requires a valid KMS decryption proof bound to the
  stored result handle (`FHE.checkSignatures`); replaying a proof for another game or
  settling twice reverts (covered by tests).

## Architecture

```
front-end/            Static demo (no build step)
  index.html          Practice / Vs House / 2-Player UI; ethers v6 + @zama-fhe/relayer-sdk via CDN
  config.js           Deployed contract address (one line to update after deploy)
fhevm-hardhat/        Official Zama Hardhat FHEVM template (v0.4.1)
  contracts/SealedMoves.sol
  test/SealedMoves.ts
  scripts/deploy-sepolia.ts
  deploy/deploy.ts
```

Frontend encryption flow (Sepolia modes):
`initSDK()` → `createInstance({ ...SepoliaConfig, network: window.ethereum })` →
`createEncryptedInput(contract, user).add8(move).encrypt()` → submit handle + proof →
`publicDecrypt([resultHandle])` → `settle(gameId, abiEncodedClearValues, decryptionProof)`.

## Run it

```bash
cd fhevm-hardhat
npm install
npm test            # mock FHEVM: 6 tests, all 9 move combos, settle proof, house mode, guards
npx hardhat compile
```

Frontend: open `front-end/index.html` (or serve the folder). Practice mode works offline;
Sepolia modes need a browser wallet on Sepolia + the contract address in `config.js`
(or pasted into the UI).

## Deploy to Sepolia

You need a throwaway Sepolia wallet with a tiny amount of test ETH (deploy costs
well under 0.001 ETH at current Sepolia gas prices). Faucets:
[Google Cloud Web3 faucet](https://cloud.google.com/application/web3/faucet/ethereum/sepolia)
(Google sign-in), [Chainlink faucet](https://faucets.chain.link/sepolia) (GitHub sign-in),
[pk910 PoW faucet](https://sepolia-faucet.pk910.de/) (browser mining).

```bash
cd fhevm-hardhat
SEPOLIA_PRIVATE_KEY=0x<throwaway-testnet-key> \
  npx hardhat run scripts/deploy-sepolia.ts --network sepolia
# then put the printed address into front-end/config.js and redeploy the site
```

**Deployment status:** see `DEPLOYMENT.md` in this repo for the current address / status.
Never use a mainnet-funded key for this — testnet throwaway only.

## Honest disclosures

- Practice mode is a **local simulation**, labelled as such in the UI. Sepolia modes are
  the real FHEVM flow.
- Tests run against the template's **mock FHEVM** (standard for local development);
  the same contract deploys unchanged to Sepolia where the real coprocessor/KMS run.
- No wagering / token stakes — scoreboard points only. (Confidential stakes via ERC-7984
  cUSDT would be the natural next step.)
- House-mode modulo bias is < 0.005% and documented; it does not favour the house in any
  exploitable way since the draw is encrypted until resolution.

## License

MIT (contract + frontend). Template portions retain their original BSD-3-Clause-Clear license.
