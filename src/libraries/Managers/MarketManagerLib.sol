// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {
	IFixedProductMarketMakerFactory
} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {MarketsStorage, Market, ClosingMarketData} from "src/libraries/storages/MarketsStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IRouterEvents as Events} from "src/interfaces/Router/IRouterEvents.sol";
import {LiquidityManagerLib} from "./LiquidityManagerLib.sol";
import {RewardsManagerLib} from "./RewardsManagerLib.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {UtilsLib} from "../UtilsLib.sol";

import {Base} from "src/Base.sol";

library MarketManagerLib {
	using SafeERC20 for IERC20;

	function createMarket(
		IAddressesProvider provider,
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 outcomeSlotCount,
		bool isMultiBinary,
		bytes calldata data
	) internal returns (uint256 marketID, address marketAddress) {
		require(outcomeSlotCount > 1, Errors.InvalidOptionsAmount());

		marketID = MarketsStorage.getMarketsStorage().marketCount++;
		bytes32 questionID = UtilsLib.hashUint256(marketID);

		bytes32 conditionID = _prepareCondition(provider, questionID, outcomeSlotCount);
		marketAddress = _createMarketContract(provider, collateralToken, conditionID, fee);

		_setupMarket(
			provider,
			marketID,
			marketAddress,
			questionID,
			conditionID,
			outcomeSlotCount,
			collateralToken
		);

		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		uint256[] memory marketIDs = new uint256[](1);
		marketIDs[0] = marketID;
		address[] memory marketAddresses = new address[](1);
		marketAddresses[0] = marketAddress;

		string memory marketType = "binary";
		if (outcomeSlotCount > 2) marketType = "multi-choice";

		if (!isMultiBinary)
			emit Events.MarketCreated(
				marketIDs,
				marketAddresses,
				marketType,
				outcomeSlotCount,
				data
			);

		if (collateralAmount > 0) {
			LiquidityManagerLib._addInitialLiquidity(
				marketID,
				collateralAmount,
				outcomeSlotCount,
				collateralToken
			);
		}
	}

	function createMultiBinaryMarket(
		IAddressesProvider provider,
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 marketsAmount,
		bytes calldata data
	) internal returns (uint256[] memory marketIDs) {
		require(address(provider) != address(0), Base.ZeroAddress());
		require(collateralToken != address(0), Base.ZeroAddress());
		require(marketsAmount > 0, Base.ZeroAmount());

		marketIDs = new uint256[](marketsAmount);
		address[] memory marketAddresses = new address[](marketsAmount);
		uint256 singleMarketCollateralAmount = collateralAmount / marketsAmount;

		if (collateralAmount > 0) {
			IERC20(collateralToken).safeTransferFrom(msg.sender, address(this), collateralAmount);
		}

		for (uint256 i = 0; i < marketsAmount; i++) {
			(marketIDs[i], marketAddresses[i]) = createMarket(
				provider,
				collateralToken,
				singleMarketCollateralAmount,
				fee,
				2,
				true,
				data
			);
		}

		emit Events.MarketCreated(marketIDs, marketAddresses, "multi-binary", 2, data);
	}

	function closeMarket(IAddressesProvider provider, uint256 optionID, uint256 marketID) internal {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());

		require(!s.markets[marketID].isClosed, Errors.MarketAlreadyClosed());
		bytes32[] memory conditionIDs = s.markets[marketID].conditionIDs;

		uint256 shareSlotCount = conditionalTokens.getOutcomeSlotCount(conditionIDs[0]);
		require(optionID < shareSlotCount, Errors.InvalidOptionID());

		s.markets[marketID].isClosed = true;

		uint256[] memory payouts = new uint256[](shareSlotCount);
		for (uint256 i = 0; i < shareSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[optionID] = 1;

		conditionalTokens.reportPayouts(s.markets[marketID].questionID, payouts);

		emit Events.MarketClosed(marketID, optionID);
	}

	function closeMultiBinaryMarket(
		IAddressesProvider provider,
		ClosingMarketData[] calldata marketsToClose
	) internal {
		for (uint256 i = 0; i < marketsToClose.length; i++) {
			closeMarket(provider, marketsToClose[i].optionIDToPayout, marketsToClose[i].marketID);
		}
	}

	function cancelMarket(IAddressesProvider provider, uint256 marketID) internal {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		Market storage market = s.markets[marketID];
		uint256 optionsCount = market.positionIDs.length;

		require(market.marketAddress != address(0), Errors.MarketDoesNotExist());
		require(!market.isClosed, Errors.MarketAlreadyClosed());

		market.isClosed = true;

		uint256[] memory payouts = new uint256[](optionsCount);
		for (uint256 i = 0; i < optionsCount; i++) {
			payouts[i] = 1;
		}

		IConditionalTokens(provider.getConditionalTokens()).reportPayouts(
			s.markets[marketID].questionID,
			payouts
		);

		emit Events.MarketCancelled(marketID);
	}

	function cancelMultiBinaryMarket(
		IAddressesProvider provider,
		uint256[] calldata marketIDs
	) internal {
		for (uint256 i = 0; i < marketIDs.length; i++) {
			cancelMarket(provider, marketIDs[i]);
		}
	}

	function _createMarketContract(
		IAddressesProvider provider,
		address collateralToken,
		bytes32 conditionID,
		uint256 fee
	) private returns (address) {
		IFixedProductMarketMakerFactory factory = IFixedProductMarketMakerFactory(
			provider.getFactory()
		);
		address conditionalTokens = provider.getConditionalTokens();
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;
		return
			factory.createFixedProductMarketMaker(
				conditionalTokens,
				collateralToken,
				conditionIDs,
				fee
			);
	}

	function _setupMarket(
		IAddressesProvider provider,
		uint256 marketID,
		address marketAddress,
		bytes32 questionID,
		bytes32 conditionID,
		uint256 shareSlotCount,
		address collateralToken
	) private {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		uint256[] memory positionIDs = _calculatePositionIDs(
			provider,
			conditionID,
			shareSlotCount,
			collateralToken
		);
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		s.markets[marketID] = Market(
			marketAddress,
			marketID,
			questionID,
			positionIDs,
			conditionIDs,
			collateralToken,
			false,
			false
		);
		address vault = provider.getVault();
		IERC20(collateralToken).approve(vault, type(uint256).max);
		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		IConditionalTokens(provider.getConditionalTokens()).setApprovalForAll(marketAddress, true);
	}

	function _calculatePositionIDs(
		IAddressesProvider provider,
		bytes32 conditionID,
		uint256 shareSlotCount,
		address collateralToken
	) private view returns (uint256[] memory positionIDs) {
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());
		positionIDs = new uint256[](shareSlotCount);
		for (uint256 i = 0; i < shareSlotCount; i++) {
			bytes32 collectionID = conditionalTokens.getCollectionId(
				bytes32(0),
				conditionID,
				uint256(1) << i
			);

			positionIDs[i] = conditionalTokens.getPositionId(IERC20(collateralToken), collectionID);
		}
		return positionIDs;
	}

	function _prepareCondition(
		IAddressesProvider provider,
		bytes32 questionID,
		uint256 shareSlotCount
	) private returns (bytes32 conditionID) {
		IConditionalTokens conditionalTokens = IConditionalTokens(provider.getConditionalTokens());
		conditionalTokens.prepareCondition(address(this), questionID, shareSlotCount);
		return conditionalTokens.getConditionId(address(this), questionID, shareSlotCount);
	}
}
