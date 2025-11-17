// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {console} from "forge-std/console.sol";

contract ExecuteBuy is RouterHarnessSetUp {
	function test_executeBuy() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);

		uint256[32] memory userSharesBalanceBefore = vault.getUserMarketShares(user1, marketID);

		uint256 outcomeTokensBought = routerHarness.executeBuy(
			marketID,
			fundingAmount,
			optionID,
			minSharesToBuy,
			user1
		);

		uint256[32] memory userSharesBalanceAfter = vault.getUserMarketShares(user1, marketID);

		assertEq(
			userSharesBalanceAfter[optionID] - outcomeTokensBought,
			userSharesBalanceBefore[optionID]
		);
	}

	function test_RevertIf_slippageTooHigh() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);
		uint256 invalidMinOutcomeTokensToBuy = 1e20;

		_depositInVault(user1, fundingAmount);

		vm.expectRevert(Errors.SlippageTooHigh.selector);
		routerHarness.executeBuy(
			marketID,
			fundingAmount,
			optionID,
			invalidMinOutcomeTokensToBuy,
			user1
		);
	}
}
