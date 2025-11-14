// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {console} from "forge-std/console.sol";

contract ExecuteBuy is HarnessSetUp {
	function test_executeBuy() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		uint256[32] memory userSharesBalanceBefore = vault.getUserMarketOutcomeTokens(
			randomUser,
			marketID
		);

		uint256 outcomeTokensBought = routerHarness.executeBuy(
			marketID,
			fundingAmount,
			outcomeTokenIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		uint256[32] memory userSharesBalanceAfter = vault.getUserMarketOutcomeTokens(
			randomUser,
			marketID
		);

		assertEq(
			userSharesBalanceAfter[outcomeTokenIndex] - outcomeTokensBought,
			userSharesBalanceBefore[outcomeTokenIndex]
		);
	}

	function test_RevertIf_slippageTooHigh() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);
		uint256 invalidMinOutcomeTokensToBuy = 1e20;

		_depositInVault(randomUser, fundingAmount);

		vm.expectRevert(Errors.SlippageTooHigh.selector);
		routerHarness.executeBuy(
			marketID,
			fundingAmount,
			outcomeTokenIndex,
			invalidMinOutcomeTokensToBuy,
			randomUser
		);
	}
}
