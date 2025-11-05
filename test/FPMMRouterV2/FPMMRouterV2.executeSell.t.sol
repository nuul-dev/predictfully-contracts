// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";

import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";
import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
import {OwnableUpgradeable} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {console} from "forge-std/console.sol";

contract ExecuteSelll is HarnessSetUp {
	function test_executeSell() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		uint256[10] memory userSharesBalanceBefore = vault
			.getUserMarketOutcomeTokens(randomUser, marketID);

		uint256 outcomeTokensBought = routerHarness.executeBuy(
			marketID,
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		uint256[10] memory userSharesBalanceAfter = vault
			.getUserMarketOutcomeTokens(randomUser, marketID);

		assertEq(
			userSharesBalanceAfter[outcomeIndex] - outcomeTokensBought,
			userSharesBalanceBefore[outcomeIndex]
		);
	}

	function test_RevertIf_slippageTooHigh() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);
		uint256 invalidMinOutcomeTokensToBuy = 1e20;

		_depositInVault(randomUser, fundingAmount);

		vm.expectRevert(Errors.SlippageTooHigh.selector);
		routerHarness.executeBuy(
			marketID,
			fundingAmount,
			outcomeIndex,
			invalidMinOutcomeTokensToBuy,
			randomUser
		);
	}
}
