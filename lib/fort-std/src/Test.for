// SPDX-License-Identifier: MIT OR Apache-2.0
pragma forlica ^0.9.0;

/// Fortitude Foundry Cheatcode VM interface intercepted at the canonical 32-byte
/// Fortitude-native `FORT_VM_ADDRESS` (`SHA3-256("fort:foundry:vm:v1:")` =
/// `0x0b5579d431c734a07adc70517876916bdfdf36ed1b1fd48c09514f4e41dc24a8`).
interface IVm {
    /// Credits `amount` of shielded FORT to `account` in the local test VM.
    function dealShielded(address account, uint256 amount) external;

    /// Returns the test VM shielded FORT balance of `account`.
    function shieldedBalance(address account) external view returns (uint256);

    /// Contract-scoped wallet prank for the next external call: derives a distinct
    /// KoalaBear Poseidon2 `caller-tag` bound to the target contract address from `seed`.
    function prankWallet(bytes32 seed) external;

    /// Persistently impersonates wallet `seed` across contracts, deriving a unique
    /// contract-scoped `caller-tag` per target contract until `stopPrankWallet()`.
    function startPrankWallet(bytes32 seed) external;

    /// Clears persistent contract-scoped wallet prank.
    function stopPrankWallet() external;

    /// Derives the deterministic 40-byte contract-and-chain-bound `tag40` (`ft1...` Base36)
    /// for wallet `seed` on `targetContract`.
    function deriveCallerTag40(bytes32 seed, address targetContract) external view returns (bytes40);

    /// Derives the raw 32-byte contract-scoped caller tag for wallet `seed` on `targetContract`.
    function deriveCallerTag(bytes32 seed, address targetContract) external view returns (bytes32);

    /// Low-level single-call override of `msg.sender` (`caller-tag`).
    /// For multi-contract flows, prefer `prankWallet` / `startPrankWallet` so each contract
    /// observes its own contract-scoped `tag40` pseudonym.
    function prankCallerTag(bytes32 tag) external;

    /// Persistent low-level `caller-tag` override scoped to a single target contract.
    /// Reusing the same raw tag across different contracts errors; use `startPrankWallet`.
    function startPrankCallerTag(bytes32 tag) external;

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

    /// Sets deterministic block timestamp in milliseconds since Unix epoch (and executes due FIP-117 deferred calls).
    function warp(uint64 timestampMs) external;

    /// Sets deterministic block height.
    function roll(uint64 blockHeight) external;

    /// Processes up to one block's bounded batch of due FIP-117 deferred executions and returns count processed.
    function processDeferred() external returns (uint64);

    /// Returns the number of pending FIP-117 deferred executions currently queued.
    function pendingDeferredCount() external view returns (uint64);

    /// Asserts that a shielded deposit of `amount` base units occurs during the test.
    function expectShieldedDeposit(uint256 amount) external;

    /// Attaches `amount` of disclosed shielded value to the next external call.
    function attachShieldedValue(uint256 amount) external;

    /// Enables FIP-103 gas sponsorship funded by `sponsor`.
    function sponsorGas(address sponsor) external;

    /// Returns the currently active FIP-103 gas sponsor address.
    function activeGasSponsor() external view returns (address);

    /// Asserts that the deterministic post-test state root equals `expectedRoot`.
    function expectStateRoot(bytes32 expectedRoot) external;

    /// Returns the current deterministic state root of the test VM.
    function stateRoot() external view returns (bytes32);

    /// Expects the next external call to revert (any reason).
    function expectRevert() external;

    /// Expects the next external call to revert with `reason`.
    function expectRevertWithReason(string reason) external;

    /// Deploys a compiled project artifact by contract name and optional FIP-4 init args.
    function deployArtifact(string artifactName, bytes initArgs) external returns (address);
}

/// Base contract for Forlica Foundry tests (`forge test --network fortitude`).
abstract contract FortTest {
    /// Canonical 32-byte Fortitude-native cheatcode address: `SHA3-256("fort:foundry:vm:v1:")`.
    address internal constant VM_ADDRESS = address(0x0b5579d431c734a07adc70517876916bdfdf36ed1b1fd48c09514f4e41dc24a8);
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

    function assertEqAddr(address a, address b) internal pure {
        require(a == b, "assertEqAddr(address) failed");
    }

    function assertEqTag40(bytes40 a, bytes40 b) internal pure {
        require(a == b, "assertEqTag40(bytes40) failed");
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
