// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken token;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        token = new MyToken(1000 ether);
    }

    function testTransferBetweenWallets() public {
        token.transfer(alice, 100 ether);
        assertEq(token.balanceOf(alice), 100 ether);

        vm.prank(alice);
        token.transfer(bob, 40 ether);
        assertEq(token.balanceOf(alice), 60 ether);
        assertEq(token.balanceOf(bob), 40 ether);
    }

    function testApproveAndTransferFrom() public {
        token.transfer(alice, 100 ether);

        vm.prank(alice);
        token.approve(bob, 30 ether);
        assertEq(token.allowance(alice, bob), 30 ether);

        vm.prank(bob);
        token.transferFrom(alice, bob, 30 ether);
        assertEq(token.balanceOf(alice), 70 ether);
        assertEq(token.balanceOf(bob), 30 ether);
        assertEq(token.allowance(alice, bob), 0);
    }

    function testTransferFromAboveAllowanceReverts() public {
        token.transfer(alice, 100 ether);
        vm.prank(alice);
        token.approve(bob, 10 ether);

        vm.prank(bob);
        vm.expectRevert("allowance too low");
        token.transferFrom(alice, bob, 11 ether);
    }

    function testTransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert("not enough balance");
        token.transfer(bob, 1 ether);
    }
}
