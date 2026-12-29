// SPDX-License-Identifier: MIT OR Apache-2.0
pragma forlica ^0.8.4;

import "../lib/fort-std/src/Test.for";
import "../src/Counter.for";

interface ICounter {
    function setNumber(uint256 newNumber) external;
    function increment() external;
    function getNumber() external view returns (uint256);
    function lastCaller() external view returns (tag32);
}

contract CounterTest is FortTest {
    ICounter internal counter;
    tag32 internal counterAddr;

    function setUp() external {
        bytes memory initArgs = abi.encodePacked(uint256(41));
        tag32 deployed = vm.deployArtifact("Counter", initArgs);
        counterAddr = deployed;
        counter = ICounter(deployed);
    }

    function testIncrement() external {
        counter.increment();
        assertEq(counter.getNumber(), 42);
    }

    function testPrankCallerTag() external {
        tag32 alice = tag32(0x1111111111111111111111111111111111111111111111111111111111111111);
        vm.prankCallerTag(alice);
        counter.setNumber(99);
        assertEq(counter.getNumber(), 99);
        assertEqTag(counter.lastCaller(), alice);
    }

    function testPrankWalletContractScoped() external {
        bytes32 aliceSeed = bytes32(0x4242424242424242424242424242424242424242424242424242424242424242);
        tag32 expectedTag = vm.deriveCallerTag(aliceSeed, counterAddr);
        vm.prankWallet(aliceSeed);
        counter.setNumber(77);
        assertEq(counter.getNumber(), 77);
        assertEqTag(counter.lastCaller(), expectedTag);
    }

    function testFortitudeCheatcodes() external {
        tag32 alice = tag32(0x1111111111111111111111111111111111111111111111111111111111111111);
        tag32 sponsor = tag32(0x2222222222222222222222222222222222222222222222222222222222222222);
        bytes32 nf = bytes32(0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa);

        vm.dealShielded(alice, 1000);
        assertEq(vm.shieldedBalance(alice), 1000);

        vm.sponsorGas(sponsor);
        assertEqTag(vm.activeGasSponsor(), sponsor);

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
