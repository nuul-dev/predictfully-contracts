// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {Base} from "src/Base.sol";

contract DecreaseBalancesOnBuyTest is VaultSetUp {
	function testFuzz_decreaseBalancesOnBuy(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		_depositAllTokens(user, amountFuzz);

		(
			uint256[32] memory wAvaxSharesBefore,
			uint256[32] memory pointsSharesBefore,
			uint256[32] memory usdtSharesBefore
		) = _getUserSharesBalances(user);

		_decreaseBalancesOnBuyForAllTokens(amountFuzz);

		(
			uint256[32] memory wAvaxSharesAfter,
			uint256[32] memory pointsSharesAfter,
			uint256[32] memory usdtSharesAfter
		) = _getUserSharesBalances(user);

		assertEq(wAvaxSharesAfter[marketID] - amountFuzz, wAvaxSharesBefore[marketID]);
		assertEq(pointsSharesAfter[marketID] - amountFuzz, pointsSharesBefore[marketID]);
		assertEq(usdtSharesAfter[marketID] - amountFuzz, usdtSharesBefore[marketID]);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.decreaseBalancesOnBuy(
			address(0),
			ROUTER_ADDRESS,
			WAVAX_ADDRESS,
			amount,
			amount,
			marketID,
			outcomeTokenIndex
		);
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			address(0),
			amount,
			amount,
			marketID,
			outcomeTokenIndex
		);

		vm.stopPrank();
	}

	function test_RevertIf_outcomeTokensZeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			WAVAX_ADDRESS,
			zeroAmount,
			zeroAmount,
			marketID,
			outcomeTokenIndex
		);
	}

	function test_RevertIf_insufficientOutcomeTokensAmount() public {
		_depositAllTokens(user, amount);

		vm.startPrank(ROUTER_ADDRESS);

		vm.expectRevert(
			abi.encodeWithSelector(IVaultErrors.InsufficientAmount.selector, amount, invalidAmount)
		);

		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			WAVAX_ADDRESS,
			invalidAmount,
			invalidAmount,
			marketID,
			outcomeTokenIndex
		);

		vm.stopPrank();
	}

	function test_RevertIf_contractIsPaused() public {
		_depositAllTokens(user, amount);

		vm.startPrank(OWNER);
		vault.pause();

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			WAVAX_ADDRESS,
			amount,
			amount,
			marketID,
			outcomeTokenIndex
		);

		vm.stopPrank();
	}

	function test_RevertIf_notInWhitelist() public {
		_depositAllTokens(user, amount);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			WAVAX_ADDRESS,
			amount,
			amount,
			marketID,
			outcomeTokenIndex
		);

		vm.stopPrank();
	}
}
