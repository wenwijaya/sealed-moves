# 📝 Submission answers — Zama Developer Program Mainnet Season 5 (Confidential Gaming)

Form: https://forms.zama.org/zama-developer-program-mainnet-season-5-confidential-gaming
Deadline: **Tue 15 Dec 2026, 18:59 WIB** (14 Dec 23:59 AOE).
Copy-paste each field. Replace `[VIDEO_LINK]`, `[X_THREAD_LINK]` after those steps are done. (Contract deployed 2026-12-12.)

---

**Project name**
```
Sealed Moves
```

**Tagline / one-liner**
```
Confidential rock-paper-scissors on FHEVM: encrypted moves, ciphertext comparison, only the result decrypts.
```

**Project description**
```
Sealed Moves is a 2-player rock-paper-scissors game (plus a solo vs-House mode) built on Zama's FHEVM on Sepolia, where confidentiality is load-bearing rather than decorative.

On a transparent chain this game is impossible: the second player reads the first player's move and always wins, and commit-reveal leaks both moves at reveal while letting the loser refuse to reveal. Sealed Moves removes the reveal phase entirely. Moves are encrypted in the player's browser with the Zama relayer SDK and submitted as externalEuint8 ciphertexts. The contract stores them with allowThis only — never granted to the opponent, spectators, or the deployer — normalises them inside the ciphertext (rem 3, so out-of-range inputs cannot cheat), and resolves the game with pure ciphertext arithmetic: diff = (move1 + 3 - move2) mod 3, result = select(diff==0, draw, select(diff==1, player1, player2)). Only the result handle is marked publicly decryptable.

Solo mode draws the house move from encrypted randomness (FHE.randEuint16() % 3), generated inside the ciphertext domain so nobody — including the deployer — can know or bias it before the result decrypts. Settlement is permissionless but proof-bound: anyone can decrypt the result via the KMS and call settle(), which verifies the KMS signature on-chain (FHE.checkSignatures) before updating the public scoreboard, so fake results revert.

The repo includes the Solidity contract (built from the official fhevm-hardhat-template), 6 passing Hardhat tests in mock FHEVM mode covering all 9 move combinations, out-of-range normalisation, KMS-proof settlement (including fake-proof rejection), house mode, state guards and deadline cancellation, plus a static frontend (Practice / Sepolia vs House / Sepolia 2-Player) hosted on GitHub Pages. Practice mode is a clearly-labelled local simulation; the Sepolia modes use the real relayer SDK encryption + public decryption flow.
```

**How does your project use confidentiality / FHE?**
```
Moves exist on-chain only as FHE ciphertext handles. They are encrypted client-side, imported with FHE.fromExternal, ACL-granted to the contract only (allowThis), compared with FHE arithmetic/select without any plaintext branching, and never made decryptable. Only the win/lose/draw result is makePubliclyDecryptable. House randomness is encrypted RNG (FHE.randEuint16). Without FHE the game cannot exist: any transparent-chain version either leaks moves or needs a trusted server / reveal phase.
```

**Live demo URL**
```
https://wenwijaya.github.io/sealed-moves/
```

**GitHub repo URL**
```
https://github.com/wenwijaya/sealed-moves
```

**Sepolia contract address**
```
0x48F45618addA64199a3d1017ea464f25899A07cD
```
(Deployed 2026-12-12, tx 0x811bae3cbf06a6803b5ec4b0f0713e849a136e52990efc94edf1f46158529047. Smoke-tested end-to-end on Sepolia: vs-House round played, result publicly decrypted, settled on-chain. See DEPLOYMENT.md.)

**Pitch video URL (3 min, real person)**
```
[VIDEO_LINK]
```

**X thread URL**
```
[X_THREAD_LINK]
```

**Team / author**
```
Solo builder — wenwijaya (Indonesia)
```

**Tech stack**
```
Solidity 0.8.27, @fhevm/solidity 0.11, official fhevm-hardhat-template, Hardhat, ethers v6, @zama-fhe/relayer-sdk 0.4.1, static HTML/JS frontend on GitHub Pages, Ethereum Sepolia.
```

**Anything else / disclosures**
```
Honest disclosures: (1) The demo's Practice mode is a local in-browser simulation, labelled as such; Sepolia modes are the real FHEVM flow. (2) Local tests run in the template's mock FHEVM mode; the contract is unchanged for Sepolia. (3) No wagering/token stakes — scoreboard points only; confidential stakes via ERC-7984 cUSDT are the natural next step. (4) House-mode modulo bias < 0.005%, documented in code.
```
