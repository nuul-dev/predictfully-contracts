 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";
// import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
// import {
// 	OwnableUpgradeable
// } from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";

// contract ValidateSellParams is HarnessSetUp {
// 	function test_RevertIf_sharesZeroAmount() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		vm.expectRevert(Errors.ZeroAmount.selector);
// 		routerHarness.validateSellParams(marketID, zeroAmount, outcomeIndex);
// 	}

// 	function test_RevertIf_marketDoesNotExist() public {
// 		_createMarket(question, fundingAmount);

// 		vm.expectRevert(Errors.MarketDoesNotExist.selector);
// 		routerHarness.validateSellParams(invalidMarketID, fundingAmount, outcomeIndex);
// 	}

// 	function test_RevertIf_InvalidOutcomeIndex() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		vm.expectRevert(Errors.InvalidOutcomeIndex.selector);
// 		routerHarness.validateSellParams(marketID, fundingAmount, invalidOutcomeIndex);
// 	}
// }
