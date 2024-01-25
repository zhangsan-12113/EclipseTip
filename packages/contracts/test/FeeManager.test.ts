import { expect } from "chai";
import { ethers } from "hardhat";

describe("FeeManager", function () {
  it("calculates fee correctly", async () => {
    const Fee = await ethers.getContractFactory("FeeManager");
    const fee = await Fee.deploy(50);
    expect(await fee.calculateFee(10_000)).to.equal(50);
  });
});
