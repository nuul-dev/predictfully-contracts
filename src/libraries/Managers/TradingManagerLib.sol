// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {MarketsStorage, Market} from "src/libraries/storages/MarketsStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";
import {Base} from "src/Base.sol";
library TradingManagerLib {
	function buyShares(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minSharesToBuy,
		address buyer
	) internal returns (uint256 sharesBought) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require(!(s.markets[marketID].isClosed), Errors.MarketAlreadyClosed());
		_validateBuyParams(marketID, investmentAmount, outcomeIndex);

		sharesBought = _executeBuy(
			provider,
			marketID,
			investmentAmount,
			outcomeIndex,
			minSharesToBuy,
			buyer
		);

		emit Events.TokensBought(buyer, marketID, outcomeIndex, investmentAmount, sharesBought);
		return sharesBought;
	}

	function sellShares(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 sharesToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	) internal returns (uint256 sharesSold) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require(!(s.markets[marketID].isClosed), Errors.MarketAlreadyClosed());
		_validateSellParams(marketID, sharesToSell, outcomeIndex);

		uint256 returnAmount = UtilsLib.calcCollateralForOutcomeShares(
			marketID,
			sharesToSell,
			outcomeIndex
		);
		require((returnAmount >= minReturnAmount), Errors.SlippageTooHigh());

		sharesSold = _executeSell(
			provider,
			marketID,
			sharesToSell,
			outcomeIndex,
			returnAmount,
			seller
		);

		emit Events.TokensSold(seller, marketID, outcomeIndex, sharesSold, returnAmount);
		return sharesSold;
	}

	function _validateSellParams(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 outcomeIndex
	) private view {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require((sharesToSell != 0), Base.ZeroAmount());
		require((s.markets[marketID].marketAddress != address(0)), Errors.MarketDoesNotExist());
		require(
			(outcomeIndex < s.markets[marketID].positionIDs.length),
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
			(outcomeIndex < s.markets[marketID].positionIDs.length),
			Errors.InvalidOutcomeIndex()
		);
	}

	function _executeBuy(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minSharesToBuy,
		address buyer
	) private returns (uint256 sharesBought) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		Market storage market = s.markets[marketID];
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);
		IVault vault = IVault(provider.getVault());

		sharesBought = fpmm.calcBuyAmount(investmentAmount, outcomeIndex);
		require((sharesBought >= minSharesToBuy), Errors.SlippageTooHigh());

		IERC20 collateralToken = fpmm.collateralToken();

		vault.decreaseBalancesOnBuy(
			buyer,
			address(this),
			address(collateralToken),
			investmentAmount,
			sharesBought,
			marketID,
			outcomeIndex
		);
		fpmm.buy(investmentAmount, outcomeIndex, minSharesToBuy);

		IConditionalTokens(provider.getConditionalTokens()).safeTransferFrom(
			address(this),
			address(vault),
			market.positionIDs[outcomeIndex],
			sharesBought,
			""
		);
	}

	function _executeSell(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 sharesToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) private returns (uint256 sharesSold) {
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
		vault.transferShares(address(this), positionIDs[outcomeIndex], sharesToSell);
		uint256 routerBalanceAfter = conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, sharesToSell);
		uint256 routerBalanceFinal = conditionalTokens.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		sharesSold = routerBalanceAfter >= routerBalanceFinal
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

		vault.increaseBalancesOnSell(
			seller,
			collateralToken,
			returnAmount,
			sharesSold,
			marketID,
			outcomeIndex
		);
	}
}
