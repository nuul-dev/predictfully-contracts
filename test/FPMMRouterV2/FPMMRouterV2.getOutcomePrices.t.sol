// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";

contract GetOutcomePrices is RouterSetUp {
	function test_ReturnsCorrectPricesForBalancedMarket() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		uint256[] memory prices = fpmmRouter.getOutcomePrices(marketID);

		assertEq(prices.length, 2, "Should return 2 prices for binary market");

		assertApproxEqRel(prices[0], 5e17, 1e16, "First outcome price should be ~0.5");
		assertApproxEqRel(prices[1], 5e17, 1e16, "Second outcome price should be ~0.5");

		assertApproxEqAbs(prices[0] + prices[1], 1e18, 1e15, "Prices should sum to 1");
	}

	function test_ReturnsCorrectPricesAfterTrade() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		_buyOutcomeTokens(marketID, randomUser);

		uint256[] memory prices = fpmmRouter.getOutcomePrices(marketID);

		assertGt(prices[0], 5e17, "Outcome 0 price should increase after buying");
		assertLt(prices[1], 5e17, "Outcome 1 price should decrease after buying outcome 0");

		assertApproxEqAbs(prices[0] + prices[1], 1e18, 1e15, "Prices should still sum to 1");
	}

	function test_RevertWhen_MarketDoesNotExist() public {
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.getOutcomePrices(invalidMarketID);
	}
}
