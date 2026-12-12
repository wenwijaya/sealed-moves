// Smoke test: one solo vs-House round on Sepolia against the deployed SealedMoves.
// Key via env SEPOLIA_PRIVATE_KEY (throwaway testnet key, never printed).
import { ethers } from "ethers";
import { createInstance, SepoliaConfig } from "@zama-fhe/relayer-sdk/node";

const CONTRACT = "0x48F45618addA64199a3d1017ea464f25899A07cD";
const RPC = process.env.SEPOLIA_RPC || "https://ethereum-sepolia-rpc.publicnode.com";
const ABI = [
  "function playVsHouse(bytes32 encMove, bytes inputProof) returns (uint256)",
  "function settle(uint256 gameId, bytes abiEncodedCleartexts, bytes decryptionProof)",
  "function gameCount() view returns (uint256)",
  "function getGame(uint256) view returns (address,address,uint8,bool,bool,bool,uint64,bytes32,uint8)",
];

const provider = new ethers.JsonRpcProvider(RPC);
const wallet = new ethers.Wallet(process.env.SEPOLIA_PRIVATE_KEY, provider);
const contract = new ethers.Contract(CONTRACT, ABI, wallet);
console.log("Player:", wallet.address, "balance:", ethers.formatEther(await provider.getBalance(wallet.address)), "ETH");

const instance = await createInstance({ ...SepoliaConfig, network: RPC });
const enc = await instance.createEncryptedInput(CONTRACT, wallet.address).add8(0).encrypt(); // Rock
console.log("Encrypted move handle:", ethers.hexlify(enc.handles[0]));

const tx = await contract.playVsHouse(enc.handles[0], enc.inputProof);
console.log("playVsHouse tx:", tx.hash);
await tx.wait();
const gameId = (await contract.gameCount()) - 1n;
const g = await contract.getGame(gameId);
console.log("Game", gameId.toString(), "state", Number(g[2]), "result handle", g[7]);

const res = await instance.publicDecrypt([g[7]]);
const clear = Number(res.clearValues[g[7]]);
console.log("Decrypted result:", clear, ["draw", "player wins", "house wins"][clear]);

const stx = await contract.settle(gameId, res.abiEncodedClearValues, res.decryptionProof);
console.log("settle tx:", stx.hash);
await stx.wait();
const g2 = await contract.getGame(gameId);
console.log("Final state:", Number(g2[2]), "(3=Settled)");
console.log("Balance left:", ethers.formatEther(await provider.getBalance(wallet.address)), "ETH");
