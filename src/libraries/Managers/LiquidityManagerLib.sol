// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {MarketsStorage} from "src/libraries/storages/MarketsStorage.sol";

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {Base} from "src/Base.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";

import {UtilsLib} from "src/libraries/UtilsLib.sol";

library LiquidityManagerLib {
	function addLiquidity(
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] memory distributionHint,
		address collateralToken
	) internal returns (uint256 sharesMinted) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require(!(s.markets[marketID].isClosed), Errors.MarketAlreadyClosed());
		require((fundingAmount > 0), Base.ZeroAmount());
		uint256 outcomeSlotCount = s.markets[marketID].positionIDs.length;
		require(
			distributionHint.length == outcomeSlotCount,
			Errors.InvalidDistributionHintLength()
		);

		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);

		uint256 balanceBefore = fpmm.balanceOf(address(this));

		IERC20(collateralToken).transferFrom(msg.sender, address(this), fundingAmount);

		fpmm.addFunding(fundingAmount, distributionHint);

		uint256 balanceAfter = fpmm.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		fpmm.transfer(msg.sender, sharesMinted);

		emit Events.LiquidityAdded(marketID, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	function removeLiquidity(uint256 marketID, uint256 tokensToRemove) internal {
		require((tokensToRemove > 0), Base.ZeroAmount());

		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		address market = s.markets[marketID].marketAddress;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		address collateralToken = s.markets[marketID].collateralToken;

		require(
			(fpmm.balanceOf(msg.sender) >= tokensToRemove),
			Base.InsufficientAmount(fpmm.balanceOf(msg.sender), tokensToRemove)
		);

		fpmm.transferFrom(msg.sender, address(this), tokensToRemove);

		uint256 collateralBefore = IERC20(collateralToken).balanceOf(address(this));

		fpmm.removeFundingToCollateral(tokensToRemove);

		uint256 collateralAfter = IERC20(collateralToken).balanceOf(address(this));
		uint256 collateralReceived = collateralAfter - collateralBefore;

		require(
			(IERC20(collateralToken).transfer(msg.sender, collateralReceived)),
			Base.TransferFailed()
		);

		emit Events.LiquidityRemoved(marketID, tokensToRemove);
	}

	// TODO: fix precition loss
	function _addInitialLiquidity(
		uint256 marketID,
		uint256 collateralAmount,
		uint256 outcomeSlotCount,
		address collateralToken
	) internal {
		uint256[] memory distributionHint = new uint256[](outcomeSlotCount);
		uint256 equalShare = 100 / outcomeSlotCount;
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			distributionHint[i] = equalShare;
		}
		addLiquidity(marketID, collateralAmount, distributionHint, collateralToken);
	}

	function withdrawMarketFees(uint256 marketID) internal returns (uint256 feeAmount) {
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);

		feeAmount = fpmm.feesWithdrawableBy(msg.sender);

		if (feeAmount > 0) {
			fpmm.withdrawFees(msg.sender);
		}

		return feeAmount;
	}
}
