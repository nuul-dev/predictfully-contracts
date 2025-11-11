// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {RouterStorage} from "src/libraries/Storages/RouterStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";

library LiquidityManagerLib {
	function addLiquidity(
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] memory distributionHint,
		address collateralToken
	) internal returns (uint256 sharesMinted) {
		if (s.markets[marketID].isClosed) revert Errors.MarketAlreadyClosed();
		if (fundingAmount == 0) revert Errors.ZeroAmount();
		if (distributionHint.length > 2) {
			revert Errors.InvalidDistributionHintLength();
		}

		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(s, marketID);

		uint256 balanceBefore = fpmm.balanceOf(address(this));

		IERC20(collateralToken).transferFrom(msg.sender, address(this), fundingAmount);

		fpmm.addFunding(fundingAmount, distributionHint);

		uint256 balanceAfter = fpmm.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		fpmm.transfer(msg.sender, sharesMinted);

		emit Events.LiquidityAdded(marketID, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	function removeLiquidity(
		RouterBase.Storage storage s,
		uint256 marketID,
		uint256 sharesToBurn
	) internal {
		if (sharesToBurn == 0) revert Errors.ZeroAmount();

		address market = s.markets[marketID].marketAddress;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		address collateralToken = s.markets[marketID].collateralToken;

		if (fpmm.balanceOf(msg.sender) < sharesToBurn) {
			revert Errors.InsufficientBalance();
		}

		fpmm.transferFrom(msg.sender, address(this), sharesToBurn);

		uint256 collateralBefore = IERC20(collateralToken).balanceOf(address(this));

		fpmm.removeFundingToCollateral(sharesToBurn);

		uint256 collateralAfter = IERC20(collateralToken).balanceOf(address(this));
		uint256 collateralReceived = collateralAfter - collateralBefore;

		if (!IERC20(collateralToken).transfer(msg.sender, collateralReceived)) {
			revert Errors.TransferFailed();
		}

		emit Events.LiquidityRemoved(marketID, sharesToBurn);
	}

	function _addInitialLiquidity(
		RouterBase.Storage storage s,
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
		addLiquidity(s, marketID, collateralAmount, distributionHint, collateralToken);
	}

	function withdrawMarketFees(
		RouterBase.Storage storage s,
		uint256 marketID
	) internal returns (uint256 feeAmount) {
		IFixedProductMarketMaker fpmm = UtilsLib.getFPMM(s, marketID);

		feeAmount = fpmm.feesWithdrawableBy(msg.sender);

		if (feeAmount > 0) {
			fpmm.withdrawFees(msg.sender);
		}

		return feeAmount;
	}
}
