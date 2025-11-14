// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DepositNativeTest is VaultSetUp {
	function test_depositNative() public {
		uint256 depositAmount = 1 ether;

		vm.deal(user1, depositAmount);

		uint256 avaxUserBalanceBefore = user1.balance;
		uint256 wAvaxUserBalanceBefore = vault.balanceOf(user1, WAVAX_ADDRESS);

		vm.prank(user1);
		(bool success, ) = address(vault).call{value: depositAmount}("");

		uint256 avaxUserBalanceAfter = user1.balance;
		uint256 wAvaxUserBalanceAfter = vault.balanceOf(user1, WAVAX_ADDRESS);

		assertEq(avaxUserBalanceBefore - depositAmount, avaxUserBalanceAfter);
		assertEq(wAvaxUserBalanceAfter - depositAmount, wAvaxUserBalanceBefore);
	}

	function test_RevertIf_contractIsPaused() public {
		vm.deal(user1, 1 ether);

		vm.startPrank(OWNER);
		vault.pause();

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		address(vault).call{value: 1 ether}("");

		vm.stopPrank();
	}
}
