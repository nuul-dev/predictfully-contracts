// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {console} from "forge-std/console.sol";

contract ExecuteSell is RouterHarnessSetUp {
	function test_executeSell() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);

		uint256 sharesBought = _buyOutcomeTokens(marketID, user1, 0);

		uint256 tokensBalanceBefore = vault.balanceOf(user1, COLLATERAL_TOKEN);

		uint256 returnAmount = routerHarness.calcCollateralForShares(
			marketID,
			sharesBought,
			optionID
		);

		routerHarness.executeSell(marketID, sharesBought, optionID, returnAmount, user1);

		uint256 tokensBalanceAfter = vault.balanceOf(user1, COLLATERAL_TOKEN);

		assertEq(tokensBalanceAfter - returnAmount, tokensBalanceBefore);
	}
}
