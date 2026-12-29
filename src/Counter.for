// SPDX-License-Identifier: MIT OR Apache-2.0
pragma forlica ^0.8.4;

/// Minimal Forlica counter contract compiled to deterministic WASI Preview 2 (`wasm32-wasip2`).
contract Counter {
    uint256 public number;
    tag32 public lastCaller;

    event NumberSet(uint256 newNumber, tag32 caller);

    constructor(uint256 initial) {
        number = initial;
        lastCaller = msg.sender;
    }

    function setNumber(uint256 newNumber) external {
        number = newNumber;
        lastCaller = msg.sender;
        emit NumberSet(newNumber, msg.sender);
    }

    function increment() external {
        number += 1;
        lastCaller = msg.sender;
    }

    function getNumber() external view returns (uint256) {
        return number;
    }
}
