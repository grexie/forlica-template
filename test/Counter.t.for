// SPDX-License-Identifier: MIT OR Apache-2.0
pragma forlica ^0.9.0;

import "../lib/fort-std/src/Test.for";
import "../src/Counter.for";

interface ICounter {
    function setNumber(uint256 newNumber) external;
    function increment() external;
    function decrement() external;
    function getNumber() external view returns (uint256);
    function lastCaller() external view returns (tag40);
    function depositCustody() external returns (uint128);
    function custodyBalances() external view returns (uint128, uint128, uint128);
    function scheduleIncrement(uint64 delayMs) external;
}

contract CounterTest is FortTest {
    ICounter internal counter;
    address internal counterAddr;

    function setUp() external {
        bytes memory initArgs = abi.encodePacked(uint256(41));
        address deployed = vm.deployArtifact("Counter", initArgs);
        counterAddr = deployed;
        counter = ICounter(deployed);
    }

    function testIncrement() external {
        counter.increment();
        assertEq(counter.getNumber(), 42);
    }

    function testExpectRevertUnderflow() external {
        bytes memory zeroInit = abi.encodePacked(uint256(0));
        ICounter zeroCounter = ICounter(vm.deployArtifact("Counter", zeroInit));
        vm.expectRevertWithReason("Counter: underflow");
        zeroCounter.decrement();
    }

    function testPrankCallerTag() external {
        bytes32 aliceRaw = bytes32(0x1111111111111111111111111111111111111111111111111111111111111111);
        bytes40 expected = tag40.forContract(aliceRaw, counterAddr);
        vm.prankCallerTag(aliceRaw);
        counter.setNumber(99);
        assertEq(counter.getNumber(), 99);
        assertEqTag40(counter.lastCaller(), expected);
    }

    function testPrankWalletContractScoped() external {
        bytes32 aliceSeed = bytes32(0x4242424242424242424242424242424242424242424242424242424242424242);
        bytes40 expectedTag = vm.deriveCallerTag40(aliceSeed, counterAddr);
        vm.prankWallet(aliceSeed);
        counter.setNumber(77);
        assertEq(counter.getNumber(), 77);
        assertEqTag40(counter.lastCaller(), expectedTag);
    }

    function testFip115CustodyDeposit() external {
        vm.attachShieldedValue(500);
        uint128 accepted = counter.depositCustody();
        assertEq(uint256(accepted), 500);
        (uint128 total, uint128 reserved, uint128 free) = counter.custodyBalances();
        assertEq(uint256(total), 500);
        assertEq(uint256(reserved), 0);
        assertEq(uint256(free), 500);
    }

    function testFip117DeferredIncrement() external {
        counter.scheduleIncrement(5000);
        assertEq(uint256(vm.pendingDeferredCount()), 1);
        assertEq(counter.getNumber(), 41);
        vm.warp(block.timestamp + 5000);
        assertEq(uint256(vm.pendingDeferredCount()), 0);
        assertEq(counter.getNumber(), 42);
    }

    function testFortitudeCheatcodes() external {
        address alice = address(0x1111111111111111111111111111111111111111111111111111111111111111);
        address sponsor = address(0x2222222222222222222222222222222222222222222222222222222222222222);
        bytes32 nf = bytes32(0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa);

        vm.dealShielded(alice, 1000);
        assertEq(vm.shieldedBalance(alice), 1000);

        vm.sponsorGas(sponsor);
        assertEqAddr(vm.activeGasSponsor(), sponsor);

        vm.advanceEpoch(2);
        assertEq(uint256(vm.currentEpoch()), 2);

        vm.expectNullifierSpent(nf);
        vm.spendNullifier(nf);
        assertTrue(vm.isNullifierSpent(nf));

        bytes32 root = vm.stateRoot();
        vm.expectStateRoot(root);
    }

    function testFuzzSetNumber(uint64 x) external {
        uint256 v = uint256(x);
        counter.setNumber(v);
        assertEq(counter.getNumber(), v);
    }
}
