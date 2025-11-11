// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {RouterStorage} from "../Storages/RouterStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {UtilsLib} from "../UtilsLib.sol";

library TradingManagerLib {
	function buyOutcomeTokens(
		RouterStorage.Storage storage s,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) internal returns (uint256 outcomeTokensBought) {
		if (s.markets[marketID].isClosed) revert Errors.MarketAlreadyClosed();

		_validateBuyParams(s, marketID, investmentAmount, outcomeIndex);

		outcomeTokensBought = _executeBuy(
			s,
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
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	) internal returns (uint256 outcomeTokensSold) {
		if (s.markets[marketID].isClosed) revert Errors.MarketAlreadyClosed();

		_validateSellParams(s, marketID, outcomeTokensToSell, outcomeIndex);

		uint256 returnAmount = calcReturnAmountForTokens(
			s,
			marketID,
			outcomeTokensToSell,
			outcomeIndex
		);
		if (returnAmount < minReturnAmount) revert Errors.SlippageTooHigh();

		outcomeTokensSold = _executeSell(
			s,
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
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) internal view returns (uint256 returnAmount) {
		if (outcomeTokensToSell == 0) revert Errors.ZeroAmount();

		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(s, marketID);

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
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) private view {
		if (outcomeTokensToSell == 0) revert Errors.ZeroAmount();
		if (s.markets[marketID].marketAddress == address(0)) {
			revert Errors.MarketDoesNotExist();
		}
		if (s.markets[marketID].positionIDs.length <= outcomeIndex) {
			revert Errors.InvalidOutcomeIndex();
		}
	}

	function _validateBuyParams(
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex
	) private view {
		if (investmentAmount == 0) revert Errors.ZeroAmount();
		address market = s.markets[marketID].marketAddress;
		if (market == address(0)) revert Errors.MarketDoesNotExist();
		if (s.markets[marketID].positionIDs.length <= outcomeIndex) {
			revert Errors.InvalidOutcomeIndex();
		}
	}

	function _executeBuy(
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) private returns (uint256 outcomeTokensBought) {
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(s, marketID);

		outcomeTokensBought = fpmm.calcBuyAmount(investmentAmount, outcomeIndex);
		if (outcomeTokensBought < minOutcomeTokensToBuy) {
			revert Errors.SlippageTooHigh();
		}

		s.markets[marketID].users.push(buyer);

		IERC20 collateralToken = fpmm.collateralToken();
		collateralToken.approve(address(s.vault), investmentAmount);

		s.vault.decreaseBalancesOnBuy(
			buyer,
			address(this),
			s.markets[marketID].collateralToken,
			investmentAmount,
			outcomeTokensBought,
			marketID,
			outcomeIndex
		);

		collateralToken.approve(address(fpmm), investmentAmount);
		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		s.conditionalTokens.safeTransferFrom(
			address(this),
			address(s.vault),
			s.markets[marketID].positionIDs[outcomeIndex],
			outcomeTokensBought,
			""
		);
	}

	function _executeSell(
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) private returns (uint256 outcomeTokensSold) {
		uint256[] memory positionIDs = s.markets[marketID].positionIDs;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(s.markets[marketID].marketAddress);
		address collateralToken = s.markets[marketID].collateralToken;

		uint256 routerBalanceBefore = s.conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		s.vault.transferOutcomeTokens(
			address(this),
			positionIDs[outcomeIndex],
			outcomeTokensToSell
		);

		uint256 routerBalanceAfter = s.conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, outcomeTokensToSell);

		uint256 routerBalanceFinal = s.conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		outcomeTokensSold = routerBalanceAfter >= routerBalanceFinal
			? routerBalanceAfter - routerBalanceFinal
			: 0;

		if (routerBalanceFinal > routerBalanceBefore) {
			s.conditionalTokens.safeTransferFrom(
				address(this),
				address(s.vault),
				positionIDs[outcomeIndex],
				routerBalanceFinal - routerBalanceBefore,
				""
			);
		}

		IERC20(collateralToken).approve(address(s.vault), returnAmount);
		s.vault.increaseBalancesOnSell(
			seller,
			s.markets[marketID].collateralToken,
			returnAmount,
			outcomeTokensSold,
			marketID,
			outcomeIndex
		);
	}
}
