// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function transfer(address to, uint256 value) external returns (bool);
}

interface IClaimRegistry {
    function isConsumed(bytes32 key) external view returns (bool);
    function consume(bytes32 key, address claimer) external;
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
    enum EnvelopeStatus { None, Active, Closed }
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
    event Funded(uint256 indexed id, address indexed from, uint256 amount, uint256 totalFund);
    event ClaimRequested(uint256 indexed id, address indexed claimer);
    event ClaimConfirmed(uint256 indexed id, address indexed claimer, uint256 amount);
    event Refunded(uint256 indexed id, uint256 amount);
    event FeesSwept(address indexed token, address indexed recipient, uint256 amount);

    uint256 public nextId;
    mapping(uint256 => Envelope) public envelopes;
    FeeManager public immutable feeManager;
    IClaimRegistry public immutable claimRegistry;

    constructor(FeeManager _feeManager, IClaimRegistry _registry) {
        feeManager = _feeManager;
        claimRegistry = _registry;
    }

    function _claimKey(uint256 id, address claimer) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(id, claimer));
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
            status: uint8(EnvelopeStatus.Active),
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
        emit Funded(id, msg.sender, amount, e.totalFund);
    }

    function claim(uint256 id) external {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        require(block.timestamp < e.deadline, "EXPIRED");
        require(!claimRegistry.isConsumed(_claimKey(id, msg.sender)), "ALREADY_CLAIMED");
        emit ClaimRequested(id, msg.sender);
    }

    function confirmClaim(uint256 id, address claimer, uint256 amount) external {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        require(block.timestamp < e.deadline, "EXPIRED");
        require(amount > 0, "ZERO_AMOUNT");
        require(e.claimedAmount + amount <= e.totalFund, "INSUFFICIENT_FUND");
        bytes32 key = _claimKey(id, claimer);
        require(!claimRegistry.isConsumed(key), "ALREADY_CLAIMED");
        uint256 fee = feeManager.calculateFee(amount);
        uint256 payout = amount - fee;
        e.claimedAmount += amount;
        require(IERC20(e.token).transfer(claimer, payout), "PAYOUT_FAILED");
        claimRegistry.consume(key, claimer);
        emit ClaimConfirmed(id, claimer, amount);
    }

    function batchConfirmClaims(
        uint256[] calldata ids,
        address[] calldata claimers,
        uint256[] calldata amounts
    ) external {
        uint256 len = ids.length;
        require(len == claimers.length && len == amounts.length, "ARRAY_LENGTH_MISMATCH");
        for (uint256 i = 0; i < len; i++) {
            confirmClaim(ids[i], claimers[i], amounts[i]);
        }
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

    function getEnvelope(uint256 id) external view returns (
        uint256,
        address,
        address,
        bytes32,
        uint256,
        uint256,
        uint256,
        uint8,
        uint8
    ) {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        return (
            e.id,
            e.creator,
            e.token,
            e.encryptedPayloadHash,
            e.totalFund,
            e.claimedAmount,
            e.deadline,
            e.status,
            e.envelopeType
        );
    }

    function remainingAmount(uint256 id) external view returns (uint256) {
        Envelope storage e = envelopes[id];
        require(e.creator != address(0), "NOT_FOUND");
        return e.totalFund - e.claimedAmount;
    }

    // Allows protocol owner (from FeeManager) to sweep accumulated fees (token balances)
    function sweepFees(address token, address recipient, uint256 amount) external {
        require(msg.sender == feeManager.owner(), "ONLY_PROTOCOL_OWNER");
        require(recipient != address(0), "BAD_RECIPIENT");
        require(IERC20(token).transfer(recipient, amount), "SWEEP_FAILED");
        emit FeesSwept(token, recipient, amount);
    }
}
// add registry reference and consume flow
