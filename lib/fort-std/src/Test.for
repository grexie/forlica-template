// SPDX-License-Identifier: MIT OR Apache-2.0
pragma forlica ^0.8.4;

/// Fortitude Foundry Cheatcode VM interface intercepted at `FORT_VM_ADDRESS`
/// (`0x0000000000000000000000007109709ecfa91a80626ff3989d68f67f5b1dd12d`).
interface IVm {
    /// Credits `amount` of shielded FORT to `account` in the local test VM.
    function dealShielded(tag32 account, uint256 amount) external;

    /// Returns the test VM shielded FORT balance of `account`.
    function shieldedBalance(tag32 account) external view returns (uint256);

    /// Overrides `msg.sender` (`caller-tag`) for the next external call.
    function prankCallerTag(tag32 tag) external;

    /// Persistently overrides `msg.sender` (`caller-tag`) until `stopPrankCallerTag()`.
    function startPrankCallerTag(tag32 tag) external;

    /// Clears persistent `caller-tag` override.
    function stopPrankCallerTag() external;

    /// Asserts that `nullifier` is spent before the test completes.
    function expectNullifierSpent(bytes32 nullifier) external;

    /// Marks `nullifier` as spent in test VM state.
    function spendNullifier(bytes32 nullifier) external;

    /// Returns whether `nullifier` has been marked spent.
    function isNullifierSpent(bytes32 nullifier) external view returns (bool);

    /// Advances consensus epoch by `epochs` (updating height & millisecond timestamp).
    function advanceEpoch(uint64 epochs) external;

    /// Returns the current consensus epoch.
    function currentEpoch() external view returns (uint64);

    /// Sets deterministic block timestamp in milliseconds since Unix epoch.
    function warp(uint64 timestampMs) external;

    /// Sets deterministic block height.
    function roll(uint64 blockHeight) external;

    /// Asserts that a shielded deposit of `amount` base units occurs during the test.
    function expectShieldedDeposit(uint256 amount) external;

    /// Attaches `amount` of disclosed shielded value to the next external call.
    function attachShieldedValue(uint256 amount) external;

    /// Enables FIP-103 gas sponsorship funded by `sponsor`.
    function sponsorGas(tag32 sponsor) external;

    /// Returns the currently active FIP-103 gas sponsor tag.
    function activeGasSponsor() external view returns (tag32);

    /// Asserts that the deterministic post-test state root equals `expectedRoot`.
    function expectStateRoot(bytes32 expectedRoot) external;

    /// Returns the current deterministic state root of the test VM.
    function stateRoot() external view returns (bytes32);

    /// Expects the next external call to revert (any reason).
    function expectRevert() external;

    /// Expects the next external call to revert with `reason`.
    function expectRevertWithReason(string reason) external;

    /// Deploys a compiled project artifact by contract name and optional FIP-4 init args.
    function deployArtifact(string artifactName, bytes initArgs) external returns (tag32);
}

/// Base contract for Forlica Foundry tests (`forge test --network fortitude`).
abstract contract FortTest {
    tag32 internal constant VM_ADDRESS = tag32(0x0000000000000000000000007109709ecfa91a80626ff3989d68f67f5b1dd12d);
    IVm internal vm;

    constructor() {
        vm = IVm(VM_ADDRESS);
    }

    function initVm() internal {
        vm = IVm(VM_ADDRESS);
    }

    function assertEq(uint256 a, uint256 b) internal pure {
        require(a == b, "assertEq(uint256) failed");
    }

    function assertEqTag(tag32 a, tag32 b) internal pure {
        require(a == b, "assertEqTag(tag32) failed");
    }

    function assertEqBytes32(bytes32 a, bytes32 b) internal pure {
        require(a == b, "assertEqBytes32(bytes32) failed");
    }

    function assertTrue(bool cond) internal pure {
        require(cond, "assertTrue failed");
    }
}
