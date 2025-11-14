// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {Base} from "src/Base.sol";

contract increaseUserPointsBalanceTest is VaultSetUp {
	function testFuzz_increaseUserPointsBalance(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		uint256 userBalanceBefore = vault.balanceOf(user1, POINTS_ADDRESS);

		vm.prank(admin);
		vault.increaseUserPointsBalance(user1, amountFuzz);

		uint256 userBalanceAfter = vault.balanceOf(user1, POINTS_ADDRESS);

		assertEq(userBalanceAfter - amountFuzz, userBalanceBefore);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.increaseUserPointsBalance(address(0), amount);
	}

	function test_RevertIf_zeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.increaseUserPointsBalance(user1, zeroAmount);
	}

	function test_RevertIf_contractIsPaused() public {
		vm.prank(OWNER);
		vault.pause();

		vm.startPrank(admin);

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.increaseUserPointsBalance(user1, amount);

		vm.stopPrank();
	}

	function test_RevertIf_notInWhitelist() public {
		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vault.increaseUserPointsBalance(user1, amount);
	}
}
