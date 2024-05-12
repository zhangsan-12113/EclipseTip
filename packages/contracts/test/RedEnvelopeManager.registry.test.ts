import { expect } from "chai";
import { ethers } from "hardhat";

describe("RedEnvelopeManager", function () {
  it("prevents double claim via registry", async () => {
    const [alice, bob] = await ethers.getSigners();
    const Fee = await ethers.getContractFactory("FeeManager");
    const fee = await Fee.deploy(50);
    const Registry = await ethers.getContractFactory("ClaimRegistry");
    const reg = await Registry.deploy();
    const Token = await ethers.getContractFactory("TestToken");
    const token = await Token.deploy();
    const Manager = await ethers.getContractFactory("RedEnvelopeManager");
    const mgr = await Manager.deploy(await fee.getAddress(), await reg.getAddress());

    const idTx = await mgr.connect(alice).createEnvelope(await token.getAddress(), ethers.ZeroHash, Math.floor(Date.now()/1000)+3600, 1);
    await idTx.wait();
    await token.mint(await alice.getAddress(), 1000n);
    await token.connect(alice).approve(await mgr.getAddress(), 1000n);
    await mgr.connect(alice).fundEnvelope(1, 500n);

    await mgr.connect(bob).claim(1);
    await mgr.connect(alice).confirmClaim(1, await bob.getAddress(), 100n);
    await expect(mgr.connect(alice).confirmClaim(1, await bob.getAddress(), 50n)).to.be.revertedWith("ALREADY_CLAIMED");
  });
});
