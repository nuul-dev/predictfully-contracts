// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";
import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";
import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Base} from "src/Base.sol";
contract WithdrawNativeTest is VaultSetUp {
	function test_withdrawNative() public {
		_depositNative(user1, 1 ether);

		uint256 avaxUserBalanceBefore = user1.balance;
		uint256 wAvaxUserBalance = vault.balanceOf(user1, WAVAX_ADDRESS);

		vm.prank(user1);
		vault.withdrawNative(wAvaxUserBalance);

		uint256 avaxUserBalanceAfter = user1.balance;

		assertEq(avaxUserBalanceAfter - wAvaxUserBalance, avaxUserBalanceBefore);
	}

	function test_RevertIf_insufficientAmount() public {
		vm.prank(user1);
		vm.expectRevert(
			abi.encodeWithSelector(
				Base.InsufficientAmount.selector,
				vault.balanceOf(user1, WAVAX_ADDRESS),
				invalidAmount
			)
		);
		vault.withdrawNative(invalidAmount);
	}

	function test_RevertIf_contractIsPaused() public {
		_depositNative(user1, amount);

		vm.prank(OWNER);
		vault.pause();

		vm.prank(user1);
		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.withdrawNative(amount);

		vm.stopPrank();
	}

	function _depositNative(address _user, uint256 _amount) public returns (bool success) {
		vm.deal(_user, _amount);

		vm.prank(_user);
		(success, ) = address(vault).call{value: _amount}("");
	}
}
