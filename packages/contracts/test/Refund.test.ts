import { expect } from "chai";
import { ethers } from "hardhat";

describe("Refund flow", function () {
  it("refunds remaining balance after deadline", async () => {
    const [alice, bob] = await ethers.getSigners();
    const Fee = await ethers.getContractFactory("FeeManager");
    const fee = await Fee.deploy(50);
    const Registry = await ethers.getContractFactory("ClaimRegistry");
    const reg = await Registry.deploy();
    const Token = await ethers.getContractFactory("TestToken");
    const token = await Token.deploy();
    const Manager = await ethers.getContractFactory("RedEnvelopeManager");
    const mgr = await Manager.deploy(await fee.getAddress(), await reg.getAddress());

    const now = Math.floor(Date.now()/1000);
    const tx = await mgr.connect(alice).createEnvelope(await token.getAddress(), ethers.ZeroHash, now+1, 1);
    await tx.wait();
    await token.mint(await alice.getAddress(), 1000n);
    await token.connect(alice).approve(await mgr.getAddress(), 1000n);
    await mgr.connect(alice).fundEnvelope(1, 500n);
    // wait 2 seconds
    await new Promise((r) => setTimeout(r, 2000));
    const balBefore = await token.balanceOf(await alice.getAddress());
    await mgr.connect(alice).refundEnvelope(1);
    const balAfter = await token.balanceOf(await alice.getAddress());
    expect(balAfter - balBefore).to.equal(500n);
  });
});
