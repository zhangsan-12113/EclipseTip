// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract ClaimRegistry {
    mapping(bytes32 => bool) public consumed;

    event Consumed(bytes32 indexed key, address indexed claimer);

    function isConsumed(bytes32 key) external view returns (bool) {
        return consumed[key];
    }

    function consume(bytes32 key, address claimer) external {
        require(!consumed[key], "ALREADY_CLAIMED");
        consumed[key] = true;
        emit Consumed(key, claimer);
    }
}
