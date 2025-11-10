// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

import {
	IFixedProductMarketMaker
} from "../interfaces/external/IFixedProductMarketMaker.sol";
import {RouterBase} from "../RouterBase.sol";
import {Errors} from "../interfaces/Errors.sol";

library UtilsLib {
	function getFPMM(
		RouterBase.Storage storage s,
		uint256 marketID
	) internal view returns (IFixedProductMarketMaker) {
		address market = s.markets[marketID].marketAddress;
		if (market == address(0)) revert Errors.MarketDoesNotExist();
		return IFixedProductMarketMaker(market);
	}

	function getOutcomePrices(
		RouterBase.Storage storage s,
		uint256 marketID
	) internal view returns (uint256[] memory prices) {
		address market = s.markets[marketID].marketAddress;
		if (market == address(0)) revert Errors.MarketDoesNotExist();

		uint256[] memory poolBalances = IFixedProductMarketMaker(market)
			.getPoolBalances();
		prices = new uint256[](poolBalances.length);

		uint totalLiquidity = 0;
		for (uint i = 0; i < poolBalances.length; ++i) {
			totalLiquidity += poolBalances[i];
		}

		for (uint i = 0; i < poolBalances.length; ++i) {
			prices[i] =
				((totalLiquidity - poolBalances[i]) * 1e18) /
				totalLiquidity;
		}
	}

	function calculateSharesBuyAmount(
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 outcomeIndex,
		uint256 amount
	) internal view returns (uint256 returnAmount) {
		if (amount == 0) revert Errors.ZeroAmount();
		IFixedProductMarketMaker fpmm = getFPMM(s, marketID);
		return fpmm.calcBuyAmount(amount, outcomeIndex);
	}
}
