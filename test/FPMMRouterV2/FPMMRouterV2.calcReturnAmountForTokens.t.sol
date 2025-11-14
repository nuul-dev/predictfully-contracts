// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

contract CalcReturnAmountForTokensTest is RouterSetUp {
	function test_calcReturnAmountForTokens() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		uint256 tokensBought = _buyOutcomeTokens(marketID, randomUser);

		uint256 returnAmount = fpmmRouter.calcReturnAmountForTokens(
			marketID,
			tokensBought,
			outcomeTokenIndex
		);

		assertTrue(returnAmount > 0);
	}

	function test_RevertIf_marketDoesNotExist() public {
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.calcReturnAmountForTokens(
			invalidMarketID,
			outcomeTokensToSell,
			outcomeTokenIndex
		);
	}
}
