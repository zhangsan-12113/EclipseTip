// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function transfer(address to, uint256 value) external returns (bool);
}

contract FeeManager {
    address public immutable owner;
    uint256 public feeBasisPoints; // e.g., 50 = 0.5%

    event FeeUpdated(uint256 oldBps, uint256 newBps);
    event FeeWithdrawn(address indexed recipient, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "ONLY_OWNER");
        _;
    }

    constructor(uint256 _bps) {
        owner = msg.sender;
        require(_bps <= 200, "FEE_TOO_HIGH");
        feeBasisPoints = _bps;
    }

    function calculateFee(uint256 amount) public view returns (uint256) {
        return (amount * feeBasisPoints) / 10_000;
    }

    function setFee(uint256 _bps) external onlyOwner {
        require(_bps <= 200, "FEE_TOO_HIGH");
        uint256 old = feeBasisPoints;
        feeBasisPoints = _bps;
        emit FeeUpdated(old, _bps);
    }
}

contract RedEnvelopeManager {
    struct Envelope {
        uint256 id;
        address creator;
        address token;
        bytes32 encryptedPayloadHash;
        uint256 totalFund;
        uint256 claimedAmount;
        uint256 deadline;
        uint8 status;
        uint8 envelopeType;
    }

    event EnvelopeCreated(uint256 indexed id, address indexed creator, address token, uint256 deadline);
    event ClaimRequested(uint256 indexed id, address indexed claimer);
    event ClaimConfirmed(uint256 indexed id, address indexed claimer, uint256 amount);
    event Refunded(uint256 indexed id, uint256 amount);

    uint256 public nextId;
    mapping(uint256 => Envelope) public envelopes;
    FeeManager public immutable feeManager;

    constructor(FeeManager _feeManager) {
        feeManager = _feeManager;
    }

    function createEnvelope(
        address token,
        bytes32 encryptedPayloadHash,
        uint256 deadline,
        uint8 envelopeType
    ) external returns (uint256 id) {
        require(deadline > block.timestamp, "BAD_DEADLINE");
        id = ++nextId;
        envelopes[id] = Envelope({
            id: id,
            creator: msg.sender,
            token: token,
            encryptedPayloadHash: encryptedPayloadHash,
            totalFund: 0,
            claimedAmount: 0,
            deadline: deadline,
            status: 1,
            envelopeType: envelopeType
        });
        emit EnvelopeCreated(id, msg.sender, token, deadline);
    }

    function fundEnvelope(uint256 id, uint256 amount) external {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        require(block.timestamp < e.deadline, "EXPIRED");
        require(amount > 0, "ZERO_AMOUNT");
        IERC20 token = IERC20(e.token);
        require(token.transferFrom(msg.sender, address(this), amount), "TRANSFER_FAILED");
        e.totalFund += amount;
    }

    function claim(uint256 id) external {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        require(block.timestamp < e.deadline, "EXPIRED");
        emit ClaimRequested(id, msg.sender);
    }

    function confirmClaim(uint256 id, address claimer, uint256 amount) external {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        require(block.timestamp < e.deadline, "EXPIRED");
        require(amount > 0, "ZERO_AMOUNT");
        require(e.claimedAmount + amount <= e.totalFund, "INSUFFICIENT_FUND");
        uint256 fee = feeManager.calculateFee(amount);
        uint256 payout = amount - fee;
        e.claimedAmount += amount;
        require(IERC20(e.token).transfer(claimer, payout), "PAYOUT_FAILED");
        emit ClaimConfirmed(id, claimer, amount);
    }

    function refundEnvelope(uint256 id) external {
        Envelope storage e = envelopes[id];
        require(msg.sender == e.creator, "ONLY_CREATOR");
        require(block.timestamp >= e.deadline, "NOT_EXPIRED");
        uint256 remaining = e.totalFund - e.claimedAmount;
        require(remaining > 0, "NOTHING_TO_REFUND");
        e.claimedAmount = e.totalFund;
        require(IERC20(e.token).transfer(e.creator, remaining), "REFUND_FAILED");
        emit Refunded(id, remaining);
    }
}
