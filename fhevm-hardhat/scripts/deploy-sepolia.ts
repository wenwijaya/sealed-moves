import { ethers } from "hardhat";

// Deploy SealedMoves to Sepolia with a throwaway testnet key:
//   SEPOLIA_PRIVATE_KEY=0x... npx hardhat run scripts/deploy-sepolia.ts --network sepolia
async function main() {
  const [deployer] = await ethers.getSigners();
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Deployer:", deployer.address, "balance:", ethers.formatEther(balance), "ETH");
  if (balance === 0n) throw new Error("Deployer has 0 Sepolia ETH — fund it from a faucet first.");
  const factory = await ethers.getContractFactory("SealedMoves");
  const contract = await factory.deploy();
  const tx = contract.deploymentTransaction();
  console.log("Deploy tx:", tx?.hash);
  await contract.waitForDeployment();
  console.log("SealedMoves deployed to:", await contract.getAddress());
  console.log("Etherscan:", `https://sepolia.etherscan.io/address/${await contract.getAddress()}`);
}
main().catch((e) => { console.error(e); process.exit(1); });
