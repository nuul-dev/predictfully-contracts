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

		_depositAllTokens(user, amountFuzz);

		uint256 userPointsBalanceBefore = vault.balanceOf(user, POINTS_ADDRESS);

		vm.prank(admin);
		vault.decreaseUserPointsBalance(user, amountFuzz);

		uint256 userPointsBalanceAfter = vault.balanceOf(user, POINTS_ADDRESS);

		assertEq(userPointsBalanceAfter + amountFuzz, userPointsBalanceBefore);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.decreaseUserPointsBalance(address(0), amount);
	}

	function test_RevertIf_zeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.decreaseUserPointsBalance(user, zeroAmount);
	}

	function test_RevertIf_userInsufficientAmount() public {
		_depositAllTokens(user, amount);

		vm.startPrank(admin);

		vm.expectRevert(
			abi.encodeWithSelector(IVaultErrors.InsufficientAmount.selector, amount, invalidAmount)
		);
		vault.decreaseUserPointsBalance(user, invalidAmount);

		vm.stopPrank();
	}

	function test_RevertIf_contractIsPaused() public {
		vm.startPrank(OWNER);

		vault.increaseUserPointsBalance(user, amount);

		vault.pause();

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.decreaseUserPointsBalance(user, amount);

		vm.stopPrank();
	}

	function test_RevertIf_notInWhitelist() public {
		_depositAllTokens(user, amount);

		vm.startPrank(user);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vault.decreaseUserPointsBalance(user, amount);

		vm.stopPrank();
	}
}
