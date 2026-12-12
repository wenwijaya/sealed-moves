# Deployment status — Sepolia

**Status: deploy-ready, awaiting a faucet drip to the throwaway deployer.**
(Updated 2026-12-12 evening WIB.)

- Throwaway deployer address: `0x8077B85177FAd8616bD05Adc3a635fb8EC17A77f`
  (generated for this project only; private key is **not** in this repo)
- Current balance: 0 Sepolia ETH (verified via public RPC)
- Deploy cost estimate: well under 0.001 ETH (Sepolia gas price was ~598 wei when checked)
- Contract compiles + 6/6 tests pass locally (mock FHEVM)

## Why it isn't deployed yet (faucet gates, checked 2026-12-12)

Every Sepolia faucet reachable without a human login is gated for a fresh throwaway wallet:

| Faucet | Gate |
|---|---|
| pk910 PoW faucet | Custom captcha required to start a session + browser mining |
| Alchemy / QuickNode / Tatum / faucets.dev | ≥0.001 ETH mainnet balance + mainnet activity on the claiming wallet |
| Chainstack | Account API key + ≥0.08 ETH mainnet |
| Google Cloud Web3 | Google account sign-in |
| Chainlink / LearnWeb3 | GitHub sign-in |
| Coinbase CDP | Developer account + API key |

No mainnet wallet was used (by design), and no captcha was bypassed.

## The 2-minute fix (human step)

1. Open https://cloud.google.com/application/web3/faucet/ethereum/sepolia
   (or https://faucets.chain.link/sepolia with GitHub).
2. Paste the deployer address above, claim (0.05 ETH is plenty).
3. Then deploy (key stays local, never commit it):

```bash
cd fhevm-hardhat
SEPOLIA_PRIVATE_KEY=0x<throwaway-key> \
  npx hardhat run scripts/deploy-sepolia.ts --network sepolia
```

4. Put the printed contract address into `front-end/config.js`, push, and update
   this file + `SUBMISSION.md` + `X_THREAD.md` with the address and deploy tx hash.

## After deployment, record here

- Contract address: _pending_
- Deploy tx: _pending_
- Etherscan: _pending_
