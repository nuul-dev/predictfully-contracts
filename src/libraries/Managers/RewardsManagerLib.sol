// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {MarketsStorage, Market} from "src/libraries/storages/MarketsStorage.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {Base} from "src/Base.sol";

library RewardsManagerLib {
	function claimMarketRewards(
		IAddressesProvider addressesProvider,
		uint256 marketID,
		uint256 optionID,
		address user
	) internal {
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

		uint256[32] memory userBalance = vault.getUserMarketShares(user, marketID);
		if (userBalance[optionID] == 0) return;

		vault.transferShares(address(this), market.positionIDs[optionID], userBalance[optionID]);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = uint256(1) << optionID;

		IERC20 collateralToken = IERC20(market.collateralToken);
		uint256 balanceBefore = collateralToken.balanceOf(address(this));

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
			userBalance[optionID],
			marketID,
			optionID
		);

		emit Events.RewardsClaimed(user, marketID, optionID, collateralAmount);
	}

	function checkUsersMarketRewards(
		IAddressesProvider provider,
		address user,
		uint256 marketID,
		uint256 optionID
	) internal view returns (bool isWinner, uint256 tokensAmount) {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		Market memory market = s.markets[marketID];

		require(market.marketAddress != address(0), Errors.MarketDoesNotExist());
		require(market.isClosed, Errors.MarketNotClosed());
		require(optionID < market.positionIDs.length, Errors.InvalidOptionID());

		IVault vault = IVault(provider.getVault());
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());

		uint256[32] memory userShares = vault.getUserMarketShares(user, marketID);
		if (userShares[optionID] == 0) return (false, 0);

		bytes32 conditionID = market.conditionIDs[0];
		uint256 payoutDenominator = conditionalTokens.payoutDenominator(conditionID);

		if (payoutDenominator == 0) return (false, 0);

		uint256 payoutNumerator = conditionalTokens.payoutNumerators(conditionID, optionID);

		if (payoutNumerator == 0) return (false, 0);

		tokensAmount = (userShares[optionID] * payoutNumerator) / payoutDenominator;

		return (tokensAmount > 0, tokensAmount);
	}
}
