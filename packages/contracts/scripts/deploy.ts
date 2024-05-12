import { ethers } from "hardhat";

async function main() {
  const Fee = await ethers.getContractFactory("FeeManager");
  const fee = await Fee.deploy(50);
  await fee.waitForDeployment();

  const Registry = await ethers.getContractFactory("ClaimRegistry");
  const registry = await Registry.deploy();
  await registry.waitForDeployment();

  const Manager = await ethers.getContractFactory("RedEnvelopeManager");
  const mgr = await Manager.deploy(await fee.getAddress(), await registry.getAddress());
  await mgr.waitForDeployment();

  console.log("FeeManager:", await fee.getAddress());
  console.log("ClaimRegistry:", await registry.getAddress());
  console.log("RedEnvelopeManager:", await mgr.getAddress());
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
