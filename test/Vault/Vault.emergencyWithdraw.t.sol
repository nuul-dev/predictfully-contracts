// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// TODO: impliment new logic and tests on main case
contract EmergencyWithdrawTest is VaultSetUp {
	function test_emergencyWithdraw() public {
		_depositAllTokens(user1, amount);

		uint256 wAvaxBalanceBefore = IERC20(WAVAX_ADDRESS).balanceOf(OWNER);
		uint256 pointsBalanceBefore = IERC20(POINTS_ADDRESS).balanceOf(OWNER);
		uint256 usdtBalanceBefore = IERC20(USDT_ADDRESS).balanceOf(OWNER);

		address[] memory tokensToWithdraw = new address[](3);
		tokensToWithdraw[0] = WAVAX_ADDRESS;
		tokensToWithdraw[1] = POINTS_ADDRESS;
		tokensToWithdraw[2] = USDT_ADDRESS;

		vm.startPrank(OWNER);

		vault.pause();

		vault.emergencyWithdraw(tokensToWithdraw);

		vm.stopPrank();

		uint256 wAvaxBalanceAfter = IERC20(WAVAX_ADDRESS).balanceOf(OWNER);
		uint256 pointsBalanceAfter = IERC20(POINTS_ADDRESS).balanceOf(OWNER);
		uint256 usdtBalanceAfter = IERC20(USDT_ADDRESS).balanceOf(OWNER);

		assertEq(wAvaxBalanceAfter - amount, wAvaxBalanceBefore);
		assertEq(pointsBalanceAfter - amount, pointsBalanceBefore);
		assertEq(usdtBalanceAfter - amount, usdtBalanceBefore);
	}

	function test_RevertIf_contractIsNotPaused() public {
		_depositAllTokens(user1, amount);

		vm.startPrank(OWNER);

		vm.expectRevert(PausableUpgradeable.ExpectedPause.selector);
		vault.emergencyWithdraw(new address[](0));

		vm.stopPrank();
	}

	function test_RevertIf_notOwner() public {
		vm.prank(OWNER);
		vault.pause();

		vm.startPrank(user1);

		vm.expectRevert(
			abi.encodeWithSelector(OwnableUpgradeable.OwnableUnauthorizedAccount.selector, user1)
		);
		vault.emergencyWithdraw(new address[](0));

		vm.stopPrank();
	}
}
