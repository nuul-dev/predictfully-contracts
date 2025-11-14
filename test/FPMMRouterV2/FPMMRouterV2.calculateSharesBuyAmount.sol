// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

contract CalculateBuyAmountTest is RouterSetUp {
	function test_calculateSharesBuyAmount() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		uint256 sharesAmount = fpmmRouter.calculateSharesBuyAmount(
			marketID,
			outcomeTokenIndex,
			fundingAmount
		);

		assertTrue(sharesAmount > 0);
	}

	// function test_calculateSharesBuyAmount_with_zero_liquidity() public {
	// 	(uint256 marketID, ) = _createMarket( 0);

	// 	_buyOutcomeTokens(marketID, randomUser);

	// 	uint256[32] memory sharesAmount = vault.getUserMarketOutcomeTokens(randomUser, marketID);
	// 	assertTrue(sharesAmount[outcomeTokenIndex] > 0);
	// }

	function test_RevertIf_marketDoesNotExist() public {
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.calculateSharesBuyAmount(invalidMarketID, outcomeTokenIndex, fundingAmount);
	}
}
