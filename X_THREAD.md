# 🧵 X Thread — Sealed Moves (copy-paste, tiap post < 280 karakter)

Ganti `[VIDEO_LINK]` sebelum posting (kontrak sudah terisi). Posting berurutan sebagai thread (reply ke post sebelumnya).
Tag @zama_fhe kalau handle-nya benar saat posting (cek dulu di X).

---

**Post 1/6**
```
🪨📄✂️ Rock-paper-scissors on a blockchain is broken: player 2 reads player 1's move and always wins.

So I built Sealed Moves — moves are FHE-encrypted, the contract compares ciphertexts, and ONLY the result decrypts. 🔒

Built on @zama_fhe FHEVM 👇
```

**Post 2/6**
```
How it works:
1️⃣ Your move is encrypted in your browser (relayer SDK)
2️⃣ On-chain there is only ciphertext — no commit, no reveal
3️⃣ The contract computes win/lose/draw on encrypted values
4️⃣ Only the result is publicly decryptable

Moves stay sealed forever. 🙈
```

**Post 3/6**
```
Why not commit-reveal?
❌ Both moves become public at reveal
❌ The loser can refuse to reveal and stall

With FHE there is no reveal phase at all. Neither player, nor spectators, nor I as the deployer can ever decrypt a move.
```

**Post 4/6**
```
Solo mode too: play vs the House 🎲

The house move is FHE.randEuint16() % 3 — encrypted randomness generated inside the ciphertext domain. Nobody can predict or bias it before the result decrypts.

Settlement verifies a KMS proof on-chain, so wins can't be faked. 🧾
```

**Post 5/6**
```
Try it 👇
🎮 Demo: https://wenwijaya.github.io/sealed-moves/
💻 Code: https://github.com/wenwijaya/sealed-moves
📜 Sepolia contract: 0x48F45618addA64199a3d1017ea464f25899A07cD
🎬 3-min pitch: [VIDEO_LINK]
```

**Post 6/6**
```
Sealed Moves is my entry for the Zama Developer Program — Mainnet Season 5: Confidential Gaming. 🏆

A simple game that is impossible on a transparent chain. That's the point of confidential computing. 🔐
```
