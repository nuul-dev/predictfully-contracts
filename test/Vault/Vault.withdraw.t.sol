// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";
import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Base} from "src/Base.sol";

contract WithdrawTest is VaultSetUp {
	function testFuzz_withdraw(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		_depositAllTokens(user1, amountFuzz);

		(
			uint256 wAvaxBalanceBefore,
			uint256 pointsBalanceBefore,
			uint256 usdtBalanceBefore
		) = _getUserTokenBalancesOnVault(user1);

		vm.startPrank(user1);

		vault.withdraw(amountFuzz, WAVAX_ADDRESS);
		vault.withdraw(amountFuzz, POINTS_ADDRESS);
		vault.withdraw(amountFuzz, USDT_ADDRESS);

		vm.stopPrank();

		(
			uint256 wAvaxBalanceAfter,
			uint256 pointsBalanceAfter,
			uint256 usdtBalanceAfter
		) = _getUserTokenBalancesOnVault(user1);

		uint256 wAvaxBalanceOfVault = IERC20(WAVAX_ADDRESS).balanceOf(user1);
		uint256 pointsBalanceOfVault = IERC20(POINTS_ADDRESS).balanceOf(user1);
		uint256 usdtBalanceOfVault = IERC20(USDT_ADDRESS).balanceOf(user1);

		assertEq(wAvaxBalanceAfter + amountFuzz, wAvaxBalanceBefore);
		assertEq(pointsBalanceAfter + amountFuzz, pointsBalanceBefore);
		assertEq(usdtBalanceAfter + amountFuzz, usdtBalanceBefore);

		assertEq(wAvaxBalanceOfVault, wAvaxBalanceBefore);
		assertEq(pointsBalanceOfVault, pointsBalanceBefore);
		assertEq(usdtBalanceOfVault, usdtBalanceBefore);
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vaultHarness.removeTokenFromList(address(0));
	}

	function test_RevertIf_zeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.withdraw(zeroAmount, WAVAX_ADDRESS);
	}

	function test_RevertIf_insufficientAmount() public {
		vm.expectRevert(
			abi.encodeWithSelector(
				Base.InsufficientAmount.selector,
				vault.balanceOf(user1, WAVAX_ADDRESS),
				invalidAmount
			)
		);
		vault.withdraw(invalidAmount, WAVAX_ADDRESS);
	}

	function test_RevertIf_contractIsPaused() public {
		_depositAllTokens(user1, amount);

		vm.prank(OWNER);
		vault.pause();

		vm.startPrank(user1);

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.withdraw(amount, WAVAX_ADDRESS);

		vm.stopPrank();
	}
}
