// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IFixedProductMarketMakerFactory} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {MarketsStorage, Market, ClosingMarketData} from "src/libraries/Storages/MarketsStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {LiquidityManagerLib} from "./LiquidityManagerLib.sol";
import {RewardsManagerLib} from "./RewardsManagerLib.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {UtilsLib} from "../UtilsLib.sol";

library MarketManagerLib {
	function createMarket(
		IAddressesProvider provider,
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 outcomeSlotCount,
		bool isMultiBinary,
		bytes32 calldata data
	) internal returns (uint256 marketID, address marketAddress) {
		require(outcomeSlotCount > 1, Errors.InvalidOutcomeSlotCount());

		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		marketID = s.marketCount++;
		bytes32 questionID = UtilsLib.hashUint256(marketID);

		bytes32 conditionID = _prepareCondition(provider, questionID, outcomeSlotCount);
		marketAddress = _createMarketContract(provider, collateralToken, conditionID, fee);

		_setupMarket(provider, marketID, marketAddress, questionID, conditionID, outcomeSlotCount, collateralToken);

		uint256[] memory marketIDs = new uint256[](1);
		marketIDs[0] = marketID;
		address[] memory marketAddresses = new address[](1);
		marketAddresses[0] = marketAddress;

		string memory marketType = "binary";
		if (outcomeSlotCount > 2) marketType = "multi-choice";

		if (!isMultiBinary) emit Events.MarketCreated(marketIDs, marketAddresses, marketType, outcomeSlotCount, data);

		if (collateralAmount > 0) {
			LiquidityManagerLib._addInitialLiquidity(s, marketID, collateralAmount, outcomeSlotCount, collateralToken);
		}
	}

	function closeMarket(IAddressesProvider provider, uint256 outcomeIndex, uint256 marketID) internal {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());

		require(!s.markets[marketID].isClosed, Errors.MarketAlreadyClosed());

		bytes32[] memory conditionIDs = s.markets[marketID].conditionIDs;

		uint256 outcomeSlotCount = conditionalTokens.getOutcomeSlotCount(conditionIDs[0]);

		s.markets[marketID].isClosed = true;

		uint256[] memory payouts = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[outcomeIndex] = 1;

		conditionalTokens.reportPayouts(s.markets[marketID].questionID, payouts);

		address[] memory users = s.markets[marketID].users;
		for (uint256 i = 0; i < users.length; i++) {
			address user = users[i];
			RewardsManagerLib.claimRewards(s, marketID, outcomeIndex, user);
		}

		emit Events.MarketClosed(marketID, outcomeIndex);
	}

	function createMultiBinaryMarket(
		IAddressesProvider provider,
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 marketsAmount,
		bytes32 calldata data
	) internal returns (uint256[] memory) {
		uint256[] memory marketIDs = new uint256[](marketsAmount);
		address[] memory marketAddresses = new address[](marketsAmount);
		uint256 singleMarketCollateralAmount = collateralAmount / marketsAmount;

		if (collateralAmount > 0) {
			IERC20(collateralToken).transferFrom(msg.sender, address(this), collateralAmount);
			IERC20(collateralToken).approve(address(this), collateralAmount);
		}

		for (uint256 i = 0; i < marketsAmount; i++) {
			(marketIDs[i], marketAddresses[i]) = createMarket(
				provider,
				collateralToken,
				singleMarketCollateralAmount,
				fee,
				2,
				false,
				data
			);
		}

		emit Events.MarketCreated(marketIDs, marketAddresses, "multi-binary", 2, data);
	}

	function closeMultiBinaryMarket(
		IAddressesProvider provider,
		Structs.ClosingMarketData[] memory marketsToClose
	) internal {
		for (uint256 i = 0; i < marketsToClose.length; i++) {
			closeMarket(provider, marketsToClose[i].outcomeIndexToPayout, marketsToClose[i].marketID);
		}
	}

	function _createMarketContract(
		IAddressesProvider provider,
		address collateralToken,
		bytes32 conditionID,
		uint256 fee
	) private returns (address) {
		IFixedProductMarketMakerFactory factory = IFixedProductMarketMakerFactory(provider.getFactory());
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;
		return factory.createFixedProductMarketMaker(address(conditionalTokens), collateralToken, conditionIDs, fee);
	}

	function _setupMarket(
		IAddressesProvider provider,
		uint256 marketID,
		address marketAddress,
		bytes32 questionID,
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) private {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		uint256[] memory positionIDs = _calculatePositionIDs(provider, conditionID, outcomeSlotCount, collateralToken);
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		s.markets[marketID] = Market(
			marketAddress,
			marketID,
			questionID,
			positionIDs,
			conditionIDs,
			new address[](0),
			collateralToken,
			false,
			false
		);

		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		IConditionalTokens(provider.getConditionalTokens()).setApprovalForAll(marketAddress, true);
	}

	function _calculatePositionIDs(
		IAddressesProvider provider,
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) private view returns (uint256[] memory positionIDs) {
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());
		positionIDs = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			bytes32 collectionID = conditionalTokens.getCollectionId(bytes32(0), conditionID, uint256(1) << i);

			positionIDs[i] = conditionalTokens.getPositionId(IERC20(collateralToken), collectionID);
		}
		return positionIDs;
	}

	function _prepareCondition(
		IAddressesProvider provider,
		bytes32 questionID,
		uint256 outcomeSlotCount
	) private returns (bytes32 conditionID) {
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());
		conditionalTokens.prepareCondition(address(this), questionID, outcomeSlotCount);
		return conditionalTokens.getConditionId(address(this), questionID, outcomeSlotCount);
	}
}
