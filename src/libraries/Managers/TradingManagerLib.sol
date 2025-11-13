// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {MarketsStorage} from "../Storages/MarketsStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {UtilsLib} from "../UtilsLib.sol";
import {Base} from "src/Base.sol";
library TradingManagerLib {
	function buyOutcomeTokens(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) internal returns (uint256 outcomeTokensBought) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require(!(s.markets[marketID].isClosed), Errors.MarketAlreadyClosed());
		_validateBuyParams(marketID, investmentAmount, outcomeIndex);

		outcomeTokensBought = _executeBuy(
			provider,
			marketID,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);

		emit Events.TokensBought(
			buyer,
			marketID,
			outcomeIndex,
			investmentAmount,
			outcomeTokensBought
		);
		return outcomeTokensBought;
	}

	function sellOutcomeTokens(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	) internal returns (uint256 outcomeTokensSold) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require(!(s.markets[marketID].isClosed), Errors.MarketAlreadyClosed());
		_validateSellParams(marketID, outcomeTokensToSell, outcomeIndex);

		uint256 returnAmount = calcReturnAmountForTokens(
			marketID,
			outcomeTokensToSell,
			outcomeIndex
		);
		require((returnAmount >= minReturnAmount), Errors.SlippageTooHigh());

		outcomeTokensSold = _executeSell(
			provider,
			marketID,
			outcomeTokensToSell,
			outcomeIndex,
			returnAmount,
			seller
		);

		emit Events.TokensSold(seller, marketID, outcomeIndex, outcomeTokensSold, returnAmount);
		return outcomeTokensSold;
	}

	function calcReturnAmountForTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) internal view returns (uint256 returnAmount) {
		require((outcomeTokensToSell > 0), Base.ZeroAmount());

		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);

		uint256 low = 1;
		uint256 high = outcomeTokensToSell * 2;
		uint256 bestReturn = 0;

		for (uint256 i = 0; i < 50; i++) {
			uint256 mid = (low + high) / 2;

			try fpmm.calcSellAmount(mid, outcomeIndex) returns (uint256 tokensRequired) {
				if (tokensRequired <= outcomeTokensToSell) {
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

	function _validateSellParams(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) private view {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require((outcomeTokensToSell != 0), Base.ZeroAmount());
		require((s.markets[marketID].marketAddress != address(0)), Errors.MarketDoesNotExist());
		require(
			(s.markets[marketID].positionIDs.length >= outcomeIndex),
			Errors.InvalidOutcomeIndex()
		);
	}

	function _validateBuyParams(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex
	) private view {
		require((investmentAmount != 0), Base.ZeroAmount());

		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		address market = s.markets[marketID].marketAddress;

		require((market != address(0)), Errors.MarketDoesNotExist());
		require(
			(s.markets[marketID].positionIDs.length >= outcomeIndex),
			Errors.InvalidOutcomeIndex()
		);
	}

	function _executeBuy(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) private returns (uint256 outcomeTokensBought) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		Market storage market = s.markets[marketID];
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);
		IVault vault = IVault(provider.getVault());

		outcomeTokensBought = fpmm.calcBuyAmount(investmentAmount, outcomeIndex);
		require((outcomeTokensBought >= minOutcomeTokensToBuy), Errors.SlippageTooHigh());

		market.push(buyer);

		IERC20 collateralToken = fpmm.collateralToken();
		collateralToken.approve(address(vault), investmentAmount);

		vault.decreaseBalancesOnBuy(
			buyer,
			address(this),
			address(collateralToken),
			investmentAmount,
			outcomeTokensBought,
			marketID,
			outcomeIndex
		);

		collateralToken.approve(address(fpmm), investmentAmount);
		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		IConditionalTokens(provider.getConditionalTokens()).safeTransferFrom(
			address(this),
			address(vault),
			market.positionIDs[outcomeIndex],
			outcomeTokensBought,
			""
		);
	}

	function _executeSell(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) private returns (uint256 outcomeTokensSold) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);
		IVault vault = IVault(provider.getVault());
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());

		uint256[] memory positionIDs = s.markets[marketID].positionIDs;
		address collateralToken = s.markets[marketID].collateralToken;

		uint256 routerBalanceBefore = conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);
		vault.transferOutcomeTokens(address(this), positionIDs[outcomeIndex], outcomeTokensToSell);
		uint256 routerBalanceAfter = conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, outcomeTokensToSell);
		uint256 routerBalanceFinal = conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		outcomeTokensSold = routerBalanceAfter >= routerBalanceFinal
			? routerBalanceAfter - routerBalanceFinal
			: 0;

		if (routerBalanceFinal > routerBalanceBefore) {
			conditionalTokens.safeTransferFrom(
				address(this),
				address(vault),
				positionIDs[outcomeIndex],
				routerBalanceFinal - routerBalanceBefore,
				""
			);
		}

		IERC20(collateralToken).approve(address(vault), returnAmount);
		vault.increaseBalancesOnSell(
			seller,
			collateralToken,
			returnAmount,
			outcomeTokensSold,
			marketID,
			outcomeIndex
		);
	}
}
