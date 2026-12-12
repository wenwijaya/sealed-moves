# Deployment status — Sepolia

**Status: DEPLOYED + smoke-tested on Sepolia (2026-12-12 ~23:32 WIB).**

- Contract address: `0x48F45618addA64199a3d1017ea464f25899A07cD`
- Deploy tx: `0x811bae3cbf06a6803b5ec4b0f0713e849a136e52990efc94edf1f46158529047`
  (block 12323432, receipt status 1, 7,405 bytes of code verified on-chain)
- Etherscan: https://sepolia.etherscan.io/address/0x48F45618addA64199a3d1017ea464f25899A07cD
- Throwaway deployer: `0x8077B85177FAd8616bD05Adc3a635fb8EC17A77f`
  (generated for this project only; private key is **not** in this repo)
- Funded by the user claiming 0.05 Sepolia ETH from a faucet
  (funding tx `0x7167790dfd3e69348d50c4d2793eeb5837ea196317525c847fc3ad443f8666f0`).
  Balance after deploy + smoke test: ~0.0499999996 ETH (Sepolia gas is negligible).

## Smoke test (real FHEVM flow on Sepolia, `fhevm-hardhat/scripts/smoke-sepolia.mjs`)

One solo vs-House round played end-to-end with the relayer SDK:

- `playVsHouse` tx: `0x5fabc79971fa0f103f8ea89807bd42a5f0622fcd903d258d5170e0df23a56bfa`
  (move encrypted client-side; only the ciphertext handle went on-chain)
- Game #0 resolved; result handle publicly decrypted via KMS → **player wins**
- `settle` tx: `0x08c3d5a147ec0a575d4e512ac4fa3e35445a1c302f33d9282ea751af999591b9`
  (KMS proof verified on-chain; final state = Settled)

## Frontend

`front-end/config.js` now points at the deployed contract, so the GitHub Pages
demo (https://wenwijaya.github.io/sealed-moves/) Sepolia modes use it directly.

## Redeploy (if ever needed)

```bash
cd fhevm-hardhat
SEPOLIA_PRIVATE_KEY=0x<throwaway-key> \
  npx hardhat run scripts/deploy-sepolia.ts --network sepolia
```

Contract compiles + 6/6 tests pass locally (mock FHEVM).
