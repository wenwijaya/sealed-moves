import { HardhatEthersSigner } from "@nomicfoundation/hardhat-ethers/signers";
import { FhevmType } from "@fhevm/hardhat-plugin";
import { expect } from "chai";
import { ethers, fhevm } from "hardhat";

import { SealedMoves, SealedMoves__factory } from "../types";

// 0 rock, 1 paper, 2 scissors. Expected result: 0 draw, 1 p1, 2 p2.
const EXPECTED: Record<string, number> = {
  "0,0": 0, "0,1": 2, "0,2": 1,
  "1,0": 1, "1,1": 0, "1,2": 2,
  "2,0": 2, "2,1": 1, "2,2": 0,
};

describe("SealedMoves", function () {
  let alice: HardhatEthersSigner;
  let bob: HardhatEthersSigner;
  let game: SealedMoves;
  let addr: string;

  before(async function () {
    const signers = await ethers.getSigners();
    alice = signers[1];
    bob = signers[2];
  });

  beforeEach(async function () {
    if (!fhevm.isMock) this.skip();
    const factory = (await ethers.getContractFactory("SealedMoves")) as SealedMoves__factory;
    game = (await factory.deploy()) as SealedMoves;
    addr = await game.getAddress();
  });

  async function encMove(signer: HardhatEthersSigner, move: number) {
    const enc = await fhevm.createEncryptedInput(addr, signer.address).add8(move).encrypt();
    return { handle: enc.handles[0], proof: enc.inputProof };
  }

  async function playPvp(m1: number, m2: number): Promise<bigint> {
    await (await game.connect(alice).createGame()).wait();
    const id = (await game.gameCount()) - 1n;
    await (await game.connect(bob).joinGame(id)).wait();
    const a = await encMove(alice, m1);
    await (await game.connect(alice).submitMove(id, a.handle, a.proof)).wait();
    const b = await encMove(bob, m2);
    await (await game.connect(bob).submitMove(id, b.handle, b.proof)).wait();
    return id;
  }

  it("resolves all 9 move combinations correctly, decrypting only the result", async function () {
    for (let m1 = 0; m1 < 3; m1++) {
      for (let m2 = 0; m2 < 3; m2++) {
        const id = await playPvp(m1, m2);
        const g = await game.getGame(id);
        expect(g.state).to.eq(2); // Resolved
        const clear = await fhevm.publicDecryptEuint(FhevmType.euint8, g.resultHandle);
        expect(Number(clear), `moves ${m1} vs ${m2}`).to.eq(EXPECTED[`${m1},${m2}`]);
      }
    }
  });

  it("normalises out-of-range encrypted inputs (5 plays as scissors)", async function () {
    const id = await playPvp(5, 1); // 5 % 3 = 2 (scissors) beats 1 (paper)
    const g = await game.getGame(id);
    const clear = await fhevm.publicDecryptEuint(FhevmType.euint8, g.resultHandle);
    expect(Number(clear)).to.eq(1);
  });

  it("settles with a KMS proof and updates the scoreboard; fake proofs revert", async function () {
    const id = await playPvp(1, 0); // paper beats rock -> alice wins
    const g = await game.getGame(id);
    const res = await fhevm.publicDecrypt([g.resultHandle]);

    await expect(game.settle(id, res.abiEncodedClearValues, "0x1234")).to.be.reverted;
    await (await game.settle(id, res.abiEncodedClearValues, res.decryptionProof)).wait();

    expect((await game.getGame(id)).state).to.eq(3); // Settled
    expect((await game.getGame(id)).clearResult).to.eq(1);
    expect(await game.wins(alice.address)).to.eq(1n);
    expect(await game.losses(bob.address)).to.eq(1n);
    await expect(game.settle(id, res.abiEncodedClearValues, res.decryptionProof)).to.be.revertedWithCustomError(
      game,
      "BadState",
    );
  });

  it("solo vs house: encrypted random house move, result in {0,1,2}", async function () {
    for (let i = 0; i < 3; i++) {
      const a = await encMove(alice, i);
      await (await game.connect(alice).playVsHouse(a.handle, a.proof)).wait();
      const id = (await game.gameCount()) - 1n;
      const g = await game.getGame(id);
      expect(g.vsHouse).to.eq(true);
      expect(g.state).to.eq(2);
      const clear = await fhevm.publicDecryptEuint(FhevmType.euint8, g.resultHandle);
      expect([0n, 1n, 2n]).to.include(clear);
    }
  });

  it("enforces turn/state guards", async function () {
    await (await game.connect(alice).createGame()).wait();
    await expect(game.connect(alice).joinGame(0)).to.be.revertedWithCustomError(game, "SelfJoin");
    const a = await encMove(alice, 0);
    await expect(game.connect(alice).submitMove(0, a.handle, a.proof)).to.be.revertedWithCustomError(
      game,
      "BadState",
    );
    await (await game.connect(bob).joinGame(0)).wait();
    await (await game.connect(alice).submitMove(0, a.handle, a.proof)).wait();
    const a2 = await encMove(alice, 1);
    await expect(game.connect(alice).submitMove(0, a2.handle, a2.proof)).to.be.revertedWithCustomError(
      game,
      "AlreadyMoved",
    );
  });

  it("cancels only after the deadline", async function () {
    await (await game.connect(alice).createGame()).wait();
    await expect(game.cancelExpired(0)).to.be.revertedWithCustomError(game, "DeadlineNotReached");
    await ethers.provider.send("evm_increaseTime", [24 * 3600 + 1]);
    await ethers.provider.send("evm_mine", []);
    await (await game.cancelExpired(0)).wait();
    expect((await game.getGame(0)).state).to.eq(4); // Cancelled
  });
});
