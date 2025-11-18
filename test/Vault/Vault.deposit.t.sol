// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {VaultStorage} from "src/libraries/storages/VaultStorage.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Base} from "src/Base.sol";

import {console} from "forge-std/console.sol";

contract DepositTest is VaultSetUp {
	function testFuzz_deposit(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		(
			uint256 wAvaxBalanceBefore,
			uint256 pointsBalanceBefore,
			uint256 usdtBalanceBefore
		) = _getUserTokenBalancesOnVault(user1);

		_dealAllTokens(user1, amountFuzz);

		vm.startPrank(user1);

		_approveAllTokens(amountFuzz);

		vault.deposit(amountFuzz, POINTS_ADDRESS);
		vault.deposit(amountFuzz, WAVAX_ADDRESS);
		vault.deposit(amountFuzz, USDT_ADDRESS);

		vm.stopPrank();

		(
			uint256 wAvaxBalanceAfter,
			uint256 pointsBalanceAfter,
			uint256 usdtBalanceAfter
		) = _getUserTokenBalancesOnVault(user1);

		assertEq(wAvaxBalanceAfter - amountFuzz, wAvaxBalanceBefore);
		assertEq(pointsBalanceAfter - amountFuzz, pointsBalanceBefore);
		assertEq(usdtBalanceAfter - amountFuzz, usdtBalanceBefore);
	}

	function test_RevertIf_tokenNotWhitelisted() public {
		vm.expectRevert(IVaultErrors.TokenNotFound.selector);
		vault.deposit(amount, UNISWAP_TOKEN_ADDRESS);
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.deposit(amount, address(0));
	}

	function test_RevertIf_zeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.deposit(zeroAmount, WAVAX_ADDRESS);
	}

	function test_RevertIf_insufficientAmount() public {
		vm.expectRevert(
			abi.encodeWithSelector(
				Base.InsufficientAmount.selector,
				IERC20(WAVAX_ADDRESS).balanceOf(msg.sender),
				invalidAmount
			)
		);
		vault.deposit(invalidAmount, WAVAX_ADDRESS);

		vm.stopPrank();
	}

	function test_RevertIf_contractIsPaused() public {
		_dealAllTokens(user1, amount);

		vm.prank(OWNER);
		vault.pause();

		vm.startPrank(user1);

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.deposit(amount, WAVAX_ADDRESS);

		vm.stopPrank();
	}
}
