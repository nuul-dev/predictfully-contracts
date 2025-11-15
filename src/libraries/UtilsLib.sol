// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IFixedProductMarketMaker} from "../interfaces/external/IFixedProductMarketMaker.sol";
import {IRouterErrors as Errors} from "../interfaces/Router/IRouterErrors.sol";
import {MarketsStorage} from "src/libraries/storages/MarketsStorage.sol";
import {Base} from "src/Base.sol";

library UtilsLib {
	function getFPMM(uint256 marketID) internal view returns (IFixedProductMarketMaker) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		address market = s.markets[marketID].marketAddress;
		require((market != address(0)), Errors.MarketDoesNotExist());
		return IFixedProductMarketMaker(market);
	}

	function getSharePrices(uint256 marketID) internal view returns (uint256[] memory prices) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		address market = s.markets[marketID].marketAddress;
		require((market != address(0)), Errors.MarketDoesNotExist());

		uint256[] memory poolBalances = IFixedProductMarketMaker(market).getPoolBalances();
		prices = new uint256[](poolBalances.length);
		uint256 totalLiquidity = 0;

		for (uint256 i = 0; i < poolBalances.length; ++i) {
			totalLiquidity += poolBalances[i];
		}
		require(totalLiquidity > 0, Base.ZeroAmount());
		for (uint256 i = 0; i < poolBalances.length; ++i) {
			prices[i] = ((totalLiquidity - poolBalances[i]) * 1e18) / totalLiquidity;
		}
	}

	function calcSharesForCollateral(
		uint256 marketID,
		uint256 optionID,
		uint256 collateralAmount
	) internal view returns (uint256 sharesAmount) {
		IFixedProductMarketMaker fpmm = getFPMM(marketID);
		return fpmm.calcBuyAmount(collateralAmount, optionID);
	}

	function calcCollateralForShares(
		uint256 marketID,
		uint256 sharesAmount,
		uint256 optionID
	) internal view returns (uint256 collateralAmount) {
		require((sharesAmount > 0), Base.ZeroAmount());

		IFixedProductMarketMaker fpmm = getFPMM(marketID);

		uint256 low = 1;
		uint256 high = sharesAmount * 2;
		uint256 bestReturn = 0;

		for (uint256 i = 0; i < 50; i++) {
			uint256 mid = (low + high) / 2;

			try fpmm.calcSellAmount(mid, optionID) returns (uint256 tokensRequired) {
				if (tokensRequired <= sharesAmount) {
					bestReturn = mid;
					low = mid + 1;
				} else {
					high = mid;
				}
			} catch {
				high = mid;
			}
			if (low >= high) break;
		}

		return bestReturn;
	}

	function calcCollateralForLPShares(
		uint256 marketID,
		uint256 lpShares
	) internal view returns (uint256 collateralAmount) {
		IFixedProductMarketMaker fpmm = getFPMM(marketID);

		uint256[] memory poolBalances = fpmm.getPoolBalances();
		uint256 totalSupply = fpmm.totalSupply();
		if (totalSupply == 0) return 0;

		uint256 minAmount = type(uint256).max;
		for (uint256 i = 0; i < poolBalances.length; i++) {
			uint256 tokenAmount = (poolBalances[i] * lpShares) / totalSupply;
			if (tokenAmount < minAmount) {
				minAmount = tokenAmount;
			}
		}

		return minAmount;
	}

	function calcLPSharesToRemove(
		uint256 marketID,
		uint256 desiredCollateral
	) internal view returns (uint256 lpShares) {
		require((desiredCollateral > 0), Base.ZeroAmount());

		IFixedProductMarketMaker fpmm = getFPMM(marketID);

		uint256 maxShares = fpmm.balanceOf(msg.sender);
		require((maxShares > 0), Base.InsufficientAmount(maxShares, desiredCollateral));

		uint256 low = 1;
		uint256 high = maxShares;
		uint256 bestShares = maxShares;

		for (uint256 i = 0; i < 50; i++) {
			uint256 mid = (low + high) / 2;

			uint256 estimatedCollateral = calcCollateralForLPShares(marketID, mid);

			if (estimatedCollateral >= desiredCollateral) {
				bestShares = mid;
				high = mid - 1;
			} else {
				low = mid + 1;
			}

			if (low > high) break;
		}

		require((bestShares > 0), Base.ZeroAmount());
		return bestShares;
	}

	function hashUint256(uint256 value) internal pure returns (bytes32 result) {
		assembly {
			mstore(0x00, value)
			result := keccak256(0x00, 0x20)
		}
	}
}
