// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {RouterStorage} from "src/libraries/Storages/RouterStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";

library RewardsManagerLib {
	function claimRewards(
		RouterStorage.Storage storage s,
		uint256 marketID,
		uint256 outcomeIndex,
		address user
	) internal {
		if (!s.markets[marketID].isClosed) revert Errors.MarketNotClosed();
		if (s.markets[marketID].marketAddress == address(0)) {
			revert Errors.ZeroAddress();
		}

		uint256[32] memory userBalance = s.vault.getUserMarketOutcomeTokens(user, marketID);
		if (userBalance[outcomeIndex] == 0) return;

		s.vault.transferOutcomeTokens(
			address(this),
			s.markets[marketID].positionIDs[outcomeIndex],
			userBalance[outcomeIndex]
		);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = uint256(1) << outcomeIndex;

		IERC20 collateralToken = IERC20(s.markets[marketID].collateralToken);
		uint256 balanceBefore = collateralToken.balanceOf(address(this));

		collateralToken.approve(address(s.vault), type(uint256).max);

		s.conditionalTokens.redeemPositions(
			collateralToken,
			bytes32(0),
			s.markets[marketID].conditionIDs[0],
			indexSets
		);

		uint256 collateralAmount = collateralToken.balanceOf(address(this)) - balanceBefore;

		s.vault.increaseBalancesOnSell(
			user,
			address(collateralToken),
			collateralAmount,
			userBalance[outcomeIndex],
			marketID,
			outcomeIndex
		);

		emit Events.RewardsClaimed(user, marketID, outcomeIndex, collateralAmount);
	}
}
