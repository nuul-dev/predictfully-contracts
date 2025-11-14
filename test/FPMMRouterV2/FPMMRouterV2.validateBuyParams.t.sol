// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";

import {Base} from "src/Base.sol";

contract ValidateBuyParams is HarnessSetUp {
	function test_RevertIf_sharesZeroAmount() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Base.ZeroAmount.selector);
		routerHarness.validateBuyParams(marketID, zeroAmount, outcomeTokenIndex);
	}

	function test_RevertIf_marketDoesNotExist() public {
		_createMarket(fundingAmount);

		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		routerHarness.validateBuyParams(invalidMarketID, fundingAmount, outcomeTokenIndex);
	}

	function test_RevertIf_InvalidOutcomeTokenIndex() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Errors.InvalidOutcomeIndex.selector);
		routerHarness.validateBuyParams(marketID, fundingAmount, invalidOutcomeIndex);
	}
}
