// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {Base} from "src/Base.sol";

contract decreaseUserPointsBalanceTest is VaultSetUp {
	function testFuzz_decreaseUserPointsBalance(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		_depositAllTokens(user1, amountFuzz);

		uint256 userPointsBalanceBefore = vault.balanceOf(user1, POINTS_ADDRESS);

		vm.prank(admin);
		vault.decreaseUserPointsBalance(user1, amountFuzz);

		uint256 userPointsBalanceAfter = vault.balanceOf(user1, POINTS_ADDRESS);

		assertEq(userPointsBalanceAfter + amountFuzz, userPointsBalanceBefore);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.decreaseUserPointsBalance(address(0), amount);
	}

	function test_RevertIf_zeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.decreaseUserPointsBalance(user1, zeroAmount);
	}

	function test_RevertIf_userInsufficientAmount() public {
		_depositAllTokens(user1, amount);

		vm.startPrank(admin);

		vm.expectRevert(
			abi.encodeWithSelector(Base.InsufficientAmount.selector, amount, invalidAmount)
		);
		vault.decreaseUserPointsBalance(user1, invalidAmount);

		vm.stopPrank();
	}

	function test_RevertIf_contractIsPaused() public {
		vm.startPrank(OWNER);

		vault.increaseUserPointsBalance(user1, amount);

		vault.pause();

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.decreaseUserPointsBalance(user1, amount);

		vm.stopPrank();
	}

	function test_RevertIf_notInWhitelist() public {
		_depositAllTokens(user1, amount);

		vm.startPrank(user1);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vault.decreaseUserPointsBalance(user1, amount);

		vm.stopPrank();
	}
}
