// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {Base} from "src/Base.sol";

contract IncreaseBalancesOnSellTest is VaultSetUp {
	function testFuzz_increaseBalancesOnSell(uint256 amountFuzz) public {
		vm.assume((amountFuzz > 0));

		_depositAllTokens(user1, amountFuzz);

		_decreaseBalancesOnBuyForAllTokens(amountFuzz);

		(
			uint256[32] memory wAvaxSharesBefore,
			uint256[32] memory pointsSharesBefore,
			uint256[32] memory usdtSharesBefore
		) = _getUserSharesBalances(user1);

		_increaseBalancesOnSellAllTokens(amountFuzz);

		(
			uint256[32] memory wAvaxSharesAfter,
			uint256[32] memory pointsSharesAfter,
			uint256[32] memory usdtSharesAfter
		) = _getUserSharesBalances(user1);

		assertEq(wAvaxSharesAfter[marketID] + amountFuzz, wAvaxSharesBefore[marketID]);
		assertEq(pointsSharesAfter[marketID] + amountFuzz, pointsSharesBefore[marketID]);
		assertEq(usdtSharesAfter[marketID] + amountFuzz, usdtSharesBefore[marketID]);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.increaseBalancesOnSell(address(0), WAVAX_ADDRESS, amount, amount, marketID, optionID);
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.increaseBalancesOnSell(user1, address(0), amount, amount, marketID, optionID);
	}

	function test_RevertIf_tokensZeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.increaseBalancesOnSell(user1, WAVAX_ADDRESS, zeroAmount, amount, marketID, optionID);
	}

	function test_RevertIf_sharesZeroAmount() public {
		vm.expectRevert(Base.ZeroAmount.selector);
		vault.increaseBalancesOnSell(user1, WAVAX_ADDRESS, amount, zeroAmount, marketID, optionID);
	}

	function test_RevertIf_contractIsPaused() public {
		_depositAllTokens(user1, amount);
		_decreaseBalancesOnBuyForAllTokens(amount);

		vm.prank(OWNER);
		vault.pause();

		vm.startPrank(ROUTER_ADDRESS);

		vm.expectRevert(PausableUpgradeable.EnforcedPause.selector);
		vault.increaseBalancesOnSell(user1, WAVAX_ADDRESS, amount, amount, marketID, optionID);

		vm.stopPrank();
	}

	function test_RevertIf_notInWhitelist() public {
		_depositAllTokens(user1, amount);
		_decreaseBalancesOnBuyForAllTokens(amount);

		vm.startPrank(user1);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vault.increaseBalancesOnSell(user1, WAVAX_ADDRESS, amount, amount, marketID, optionID);

		vm.stopPrank();
	}

	function _increaseBalancesOnSellAllTokens(uint256 _amount) internal {
		vm.startPrank(ROUTER_ADDRESS);

		_approveAllTokens(_amount);

		vault.increaseBalancesOnSell(user1, WAVAX_ADDRESS, _amount, _amount, marketID, optionID);
		vault.increaseBalancesOnSell(
			user1,
			POINTS_ADDRESS,
			_amount,
			_amount,
			marketID + 1,
			optionID
		);
		vault.increaseBalancesOnSell(user1, USDT_ADDRESS, _amount, _amount, marketID + 2, optionID);

		vm.stopPrank();
	}
}
