// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {MarketsStorage} from "src/libraries/storages/MarketsStorage.sol";

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {Base} from "src/Base.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";

import {UtilsLib} from "src/libraries/UtilsLib.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

library LiquidityManagerLib {
	using SafeERC20 for IERC20;

	function addLiquidity(
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] memory distributionHint,
		address collateralToken
	) internal returns (uint256 sharesMinted) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();

		require((s.markets[marketID].marketAddress != address(0)), Errors.MarketDoesNotExist());
		require(!(s.markets[marketID].isClosed), Errors.MarketAlreadyClosed());
		require((fundingAmount > 0), Base.ZeroAmount());
		uint256 shareSlotCount = s.markets[marketID].positionIDs.length;
		require(distributionHint.length == shareSlotCount, Errors.InvalidDistributionHintLength());

		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);

		uint256 balanceBefore = fpmm.balanceOf(address(this));

		IERC20(collateralToken).safeTransferFrom(msg.sender, address(this), fundingAmount);

		fpmm.addFunding(fundingAmount, distributionHint);

		uint256 balanceAfter = fpmm.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		require(fpmm.transfer(msg.sender, sharesMinted), Base.TransferFailed());

		emit Events.LiquidityAdded(marketID, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	function removeLiquidity(
		IAddressesProvider provider,
		uint256 marketID,
		uint256 minCollateralToReceive
	) internal returns (uint256 lpSharesBurned) {
		require((minCollateralToReceive > 0), Base.ZeroAmount());

		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(marketID);
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());

		uint256 sharesToBurn = UtilsLib.calcLPSharesToRemove(marketID, minCollateralToReceive);

		require(
			(fpmm.balanceOf(msg.sender) >= sharesToBurn),
			Base.InsufficientAmount(fpmm.balanceOf(msg.sender), sharesToBurn)
		);

		require(fpmm.transferFrom(msg.sender, address(this), sharesToBurn), Base.TransferFailed());

		uint256 collateralBefore = IERC20(fpmm.collateralToken()).balanceOf(address(this));

		uint256[] memory positionIDs = s.markets[marketID].positionIDs;
		uint256[] memory outcomeBalancesBefore = new uint256[](positionIDs.length);
		for (uint256 i = 0; i < positionIDs.length; i++) {
			outcomeBalancesBefore[i] = conditionalTokens.balanceOf(address(this), positionIDs[i]);
		}

		fpmm.removeFundingToCollateral(sharesToBurn);

		uint256 collateralAfter = IERC20(fpmm.collateralToken()).balanceOf(address(this));
		uint256 actualCollateralReceived = collateralAfter - collateralBefore;

		require(
			actualCollateralReceived >= minCollateralToReceive,
			Base.InsufficientAmount(actualCollateralReceived, minCollateralToReceive)
		);

		if (actualCollateralReceived > 0) {
			IERC20(fpmm.collateralToken()).safeTransfer(msg.sender, actualCollateralReceived);
		}

		for (uint256 i = 0; i < positionIDs.length; i++) {
			uint256 outcomeBalanceAfter = conditionalTokens.balanceOf(
				address(this),
				positionIDs[i]
			);
			uint256 outcomeReceived = outcomeBalanceAfter - outcomeBalancesBefore[i];

			if (outcomeReceived > 0) {
				conditionalTokens.safeTransferFrom(
					address(this),
					msg.sender,
					positionIDs[i],
					outcomeReceived,
					""
				);
			}
		}

		emit Events.LiquidityRemoved(marketID, sharesToBurn);

		return sharesToBurn;
	}

	function _addInitialLiquidity(
		uint256 marketID,
		uint256 collateralAmount,
		uint256 shareSlotCount,
		address collateralToken
	) internal {
		uint256[] memory distributionHint = new uint256[](shareSlotCount);
		uint256 equalShare = 10000 / shareSlotCount;
		for (uint256 i = 0; i < shareSlotCount; i++) {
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
