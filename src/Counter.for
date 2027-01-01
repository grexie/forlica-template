// SPDX-License-Identifier: MIT OR Apache-2.0
pragma forlica ^0.9.0;

/// Minimal Forlica counter contract compiled to deterministic WASI Preview 2 (`wasm32-wasip2`).
contract Counter {
    uint256 public number;
    tag40 public lastCaller;

    event NumberSet(uint256 newNumber, tag40 caller);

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

    function decrement() external {
        require(number > 0, "Counter: underflow");
        number -= 1;
        lastCaller = msg.sender;
    }

    function getNumber() external view returns (uint256) {
        return number;
    }

    /// Accepts attached shielded FORT into FIP-115 Mode A contract custody.
    function depositCustody() external returns (uint128) {
        return custody.accept();
    }

    /// Returns `(total, reserved, free)` FIP-115 Mode A custody balances.
    function custodyBalances() external view returns (uint128, uint128, uint128) {
        return custody.balances();
    }

    /// Schedules a FIP-117 deferred increment at `block.timestamp + delayMs`.
    function scheduleIncrement(uint64 delayMs) external {
        defer(block.timestamp + delayMs, 300000) {
            this.number += 1;
        }
    }
}
