# 🎬 Pitch Video Script — Sealed Moves (max 3 minutes, real person)

**Aturan Zama:** video harus orang asli (wajah + suara sendiri). Video/voice AI tidak dinilai.
Rekam pakai HP, posisi tegak (portrait) atau miring (landscape) — dua-duanya boleh, landscape lebih aman.
Target durasi: **2 menit 30 detik – 2 menit 50 detik**. Jangan lebih dari 3 menit.

## Persiapan (5 menit)
- Ruangan terang, wajah menghadap cahaya (jendela di depan, bukan di belakang).
- HP disandarkan stabil, kamera sejajar mata. Mode pesawat ON biar tidak ada notifikasi.
- Siapkan laptop/HP kedua (atau tab lain) membuka demo: https://wenwijaya.github.io/sealed-moves/
  untuk bagian demo — rekam layar (screen record) terpisah, lalu gabung, ATAU tunjukkan layar ke kamera.
  Cara paling gampang: rekam wajah full, lalu saat bagian demo, rekam layar HP sambil tetap ngomong.
- Latihan baca 2–3 kali. Tidak harus hafal sempurna — boleh lihat catatan, yang penting natural.

## Shot list
| Waktu | Gambar | Isi |
|---|---|---|
| 0:00–0:25 | Wajah ke kamera | Hook: masalah RPS di blockchain |
| 0:25–1:00 | Wajah / demo practice | Kenalkan Sealed Moves |
| 1:00–1:50 | Rekam layar demo | Main 1 ronde vs House (Sepolia kalau sudah deploy; kalau belum, Practice + jelaskan) |
| 1:50–2:30 | Wajah | Cara kerja FHE + fairness |
| 2:30–2:50 | Wajah | Penutup + ajakan coba |

## Script kata-per-kata (bahasa Inggris sederhana)

> **(0:00)** "Hi, I'm [nama kamu] from Indonesia. This is Sealed Moves —
> rock, paper, scissors… but nobody can see your move. Not your opponent.
> Not anyone watching the blockchain. Ever."
>
> *(pronunciation: "Hi, aim … from In-do-NEE-zee-a. Dis is Sealed Moves — rok, PAY-per, SIZ-ers… bat NO-ba-di ken si yor muv.")*
>
> **(0:25)** "On a normal blockchain, this game is broken. The second player
> can read the first player's move… and always win. Commit-and-reveal helps,
> but then both moves become public, and the loser can refuse to reveal.
> So we removed the reveal completely."
>
> **(1:00)** "Here is the demo. I pick my move… and it is encrypted in my
> browser, with Zama's FHE. On-chain, there is only ciphertext.
> The contract compares the two encrypted moves — while they are still encrypted —
> and only the result can be decrypted. Win, lose, or draw. That is all anyone learns."
>
> **(1:50)** "In solo mode, the house move comes from encrypted randomness
> inside FHEVM, so nobody can predict it or cheat — not even me, the developer.
> And the result is verified on-chain with a KMS proof before the score updates,
> so nobody can fake a win."
>
> **(2:30)** "Sealed Moves is live on Sepolia, open source, and the demo link
> is below. A simple game… that is impossible without confidential computing.
> Thank you!"

## Tips biar lolos penilaian
- Sebut **"encrypted"**, **"only the result decrypts"**, dan **"impossible on a transparent chain"** — itu poin penilaian confidentiality.
- Tunjukkan demo beneran jalan (klik move → hasil keluar), jangan cuma slide.
- Kalau kontrak Sepolia sudah ter-deploy saat rekam: main mode **Sepolia vs House** dan tunjukkan transaksi di Etherscan sebentar. Kalau belum: pakai Practice dan bilang jujur "practice mode" — jangan mengaku on-chain kalau bukan.
- Upload ke YouTube (public atau unlisted boleh? — pakai **public** biar aman), judul:
  `Sealed Moves — Confidential Rock-Paper-Scissors on Zama FHEVM`
- Simpan link YouTube untuk form submission + X thread.
