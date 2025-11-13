// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {MarketsStorage, Market} from "src/libraries/Storages/MarketsStorage.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {Base} from "src/Base.sol";

library RewardsManagerLib {
	function claimMarketRewards(
		IAddressesProvider addressesProvider,
		uint256 marketID,
		uint256 outcomeIndex,
		address user
	) public {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		Market storage market = s.markets[marketID];

		IConditionalTokens conditionalTokens = IConditionalTokens(
			addressesProvider.getConditionalTokens()
		);
		IVault vault = IVault(addressesProvider.getVault());

		if (!market.isClosed) revert Errors.MarketNotClosed();
		if (market.marketAddress == address(0)) {
			revert Base.ZeroAddress();
		}

		uint256[32] memory userBalance = vault.getUserMarketOutcomeTokens(user, marketID);
		if (userBalance[outcomeIndex] == 0) return;

		vault.transferOutcomeTokens(
			address(this),
			market.positionIDs[outcomeIndex],
			userBalance[outcomeIndex]
		);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = uint256(1) << outcomeIndex;

		IERC20 collateralToken = IERC20(market.collateralToken);
		uint256 balanceBefore = collateralToken.balanceOf(address(this));

		collateralToken.approve(address(vault), type(uint256).max);

		conditionalTokens.redeemPositions(
			collateralToken,
			bytes32(0),
			s.markets[marketID].conditionIDs[0],
			indexSets
		);

		uint256 collateralAmount = collateralToken.balanceOf(address(this)) - balanceBefore;

		vault.increaseBalancesOnSell(
			user,
			address(collateralToken),
			collateralAmount,
			userBalance[outcomeIndex],
			marketID,
			outcomeIndex
		);

		emit Events.RewardsClaimed(user, marketID, outcomeIndex, collateralAmount);
	}

	// TODO: Implement this function
	function checkUsersMarketRewards(
		address user,
		uint256 marketID,
		uint256 optionID
	) internal view returns (bool, uint256) {
		return (true, 0);
	}
}
