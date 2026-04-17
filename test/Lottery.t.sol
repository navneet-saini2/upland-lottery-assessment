// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Lottery.sol";

contract LotteryTest is Test {
    Lottery lottery;

    address player = address(1);

    function setUp() public {
        lottery = new Lottery();

        // give ETH to player
        vm.deal(player, 1 ether);
    }

    function testPlaceBet() public {
        vm.prank(player);
        lottery.placeBet{value: 0.01 ether}();

        (address betPlayer, uint256 amount, , ) = lottery.bets(0);

        assertEq(betPlayer, player);
        assertEq(amount, 0.01 ether);
    }

    function testRevertIfNotEnoughETH() public {
        vm.prank(player);
        vm.expectRevert();
        lottery.placeBet{value: 0.001 ether}();
    }

    function testResolveBetRevertsIfBlockhashNotAvailable() public {
        vm.prank(player);
        lottery.placeBet{value: 0.01 ether}();

        vm.roll(block.number + 1);

        vm.expectRevert();
        lottery.resolveBet(0);
    }

    function testCannotClaimTwice() public {
        vm.prank(player);
        lottery.placeBet{value: 0.01 ether}();

        vm.roll(block.number + 300);

        vm.expectRevert();
        lottery.resolveBet(0);
    }

    function testBlockhashExpiry() public {
        vm.prank(player);
        lottery.placeBet{value: 0.01 ether}();

        // move 300 blocks forward (beyond 256 limit)
        vm.roll(block.number + 300);

        vm.expectRevert();
        lottery.resolveBet(0);
    }
}
