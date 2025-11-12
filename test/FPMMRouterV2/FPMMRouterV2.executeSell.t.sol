 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";
// import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
// import {
// 	OwnableUpgradeable
// } from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
// import {console} from "forge-std/console.sol";

// contract ExecuteSelll is HarnessSetUp {
// 	function test_executeSell() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		_depositInVault(randomUser, fundingAmount);

// 		uint256 sharesBought = _buyOutcomeTokens(marketID, randomUser);

// 		uint256 tokensBalanceBefore = vault.balanceOf(randomUser, collateralToken);

// 		uint256 returnAmount = routerHarness.calcReturnAmountForTokens(
// 			marketID,
// 			sharesBought,
// 			outcomeIndex
// 		);

// 		routerHarness.executeSell(marketID, sharesBought, outcomeIndex, returnAmount, randomUser);

// 		uint256 tokensBalanceAfter = vault.balanceOf(randomUser, collateralToken);

// 		assertEq(tokensBalanceAfter - returnAmount, tokensBalanceBefore);
// 	}
// }
