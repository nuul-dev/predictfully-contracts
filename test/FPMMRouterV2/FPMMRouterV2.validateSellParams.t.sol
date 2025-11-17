// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {Base} from "src/Base.sol";

contract ValidateSellParams is RouterHarnessSetUp {
	function test_RevertIf_sharesZeroAmount() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Base.ZeroAmount.selector);
		routerHarness.validateSellParams(marketID, zeroAmount, optionID);
	}

	function test_RevertIf_marketDoesNotExist() public {
		_createMarket(fundingAmount);

		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		routerHarness.validateSellParams(invalidMarketID, fundingAmount, optionID);
	}

	function test_RevertIf_InvalidOutcomeTokenIndex() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Errors.InvalidOptionID.selector);
		routerHarness.validateSellParams(marketID, fundingAmount, invalidOptionID);
	}
}
