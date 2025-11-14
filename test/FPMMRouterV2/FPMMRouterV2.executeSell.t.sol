// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {console} from "forge-std/console.sol";

contract ExecuteSell is HarnessSetUp {
	function test_executeSell() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		uint256 sharesBought = _buyOutcomeTokens(marketID, randomUser);

		uint256 tokensBalanceBefore = vault.balanceOf(randomUser, COLLATERAL_TOKEN);

		uint256 returnAmount = routerHarness.calcReturnAmountForTokens(
			marketID,
			sharesBought,
			outcomeTokenIndex
		);

		routerHarness.executeSell(
			marketID,
			sharesBought,
			outcomeTokenIndex,
			returnAmount,
			randomUser
		);

		uint256 tokensBalanceAfter = vault.balanceOf(randomUser, COLLATERAL_TOKEN);

		assertEq(tokensBalanceAfter - returnAmount, tokensBalanceBefore);
	}
}
