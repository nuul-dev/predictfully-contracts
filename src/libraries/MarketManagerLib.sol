// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {
	IConditionalTokens
} from "../interfaces/external/IConditionalTokens.sol";
import {
	IFixedProductMarketMaker
} from "../interfaces/external/IFixedProductMarketMaker.sol";
import {RouterBase} from "../RouterBase.sol";
import {Structs} from "../interfaces/Structs.sol";
import {Errors} from "../interfaces/Errors.sol";
import {Events} from "../interfaces/Events.sol";
import {LiquidityManagerLib} from "./LiquidityManagerLib.sol";
import {RewardsManagerLib} from "./RewardsManagerLib.sol";

library MarketManagerLib {
	function createMarket(
		RouterBase.Storage storage s,
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32 questionID,
		uint256 outcomeSlotCount
	) internal returns (uint256 marketID, address marketAddress) {
		if (questionID == 0) revert Errors.InvalidQuestionID();
		if (outcomeSlotCount <= 1) revert Errors.InvalidOutcomeSlotCount();

		marketID = s.marketCount++;

		bytes32 conditionID = _prepareCondition(
			s,
			questionID,
			outcomeSlotCount
		);
		marketAddress = _createMarketContract(
			s,
			collateralToken,
			conditionID,
			fee
		);

		_setupMarket(
			s,
			marketID,
			marketAddress,
			questionID,
			conditionID,
			outcomeSlotCount,
			collateralToken
		);

		if (collateralAmount > 0) {
			LiquidityManagerLib._addInitialLiquidity(
				s,
				marketID,
				collateralAmount,
				outcomeSlotCount,
				collateralToken
			);
		}

		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		uint256[] memory marketIDs = new uint256[](1);
		marketIDs[0] = marketID;
		address[] memory marketAddresses = new address[](1);
		marketAddresses[0] = marketAddress;

		string memory marketType = "binary";
		if (outcomeSlotCount > 2) marketType = "multi-choice";

		emit Events.MarketCreated(
			marketIDs,
			marketAddresses,
			marketType,
			outcomeSlotCount
		);
	}

	function closeMarket(
		RouterBase.Storage storage s,
		uint256 outcomeIndex,
		uint256 marketID
	) internal {
		if (s.markets[marketID].isClosed) revert Errors.MarketAlreadyClosed();

		bytes32[] memory conditionIDs = s.markets[marketID].conditionIDs;

		uint256 outcomeSlotCount = s.conditionalTokens.getOutcomeSlotCount(
			conditionIDs[0]
		);

		s.markets[marketID].isClosed = true;

		uint256[] memory payouts = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[outcomeIndex] = 1;

		s.conditionalTokens.reportPayouts(
			s.markets[marketID].questionID,
			payouts
		);

		address[] memory users = s.markets[marketID].users;
		for (uint256 i = 0; i < users.length; i++) {
			address user = users[i];
			RewardsManagerLib.claimRewards(s, marketID, outcomeIndex, user);
		}

		emit Events.MarketClosed(marketID, outcomeIndex);
	}

	function createMultiBinaryMarket(
		RouterBase.Storage storage s,
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIDs
	) internal returns (uint256[] memory marketIDs) {
		marketIDs = new uint256[](questionIDs.length);
		address[] memory marketAddresses = new address[](questionIDs.length);
		uint256 singleMarketCollateralAmount = collateralAmount /
			questionIDs.length;

		if (collateralAmount > 0) {
			IERC20(collateralToken).transferFrom(
				msg.sender,
				address(this),
				collateralAmount
			);
			IERC20(collateralToken).approve(address(this), collateralAmount);
		}

		for (uint256 i = 0; i < questionIDs.length; i++) {
			(marketIDs[i], marketAddresses[i]) = createMarket(
				s,
				collateralToken,
				singleMarketCollateralAmount,
				fee,
				questionIDs[i],
				2
			);
		}

		emit Events.MarketCreated(
			marketIDs,
			marketAddresses,
			"multi-binary",
			2
		);
	}

	function closeMultiBinaryMarket(
		RouterBase.Storage storage s,
		Structs.ClosingMarketData[] memory marketsToClose
	) internal {
		for (uint256 i = 0; i < marketsToClose.length; i++) {
			closeMarket(
				s,
				marketsToClose[i].outcomeIndexToPayout,
				marketsToClose[i].marketID
			);
		}
	}

	function _createMarketContract(
		RouterBase.Storage storage s,
		address collateralToken,
		bytes32 conditionID,
		uint256 fee
	) private returns (address) {
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;
		return
			s.factory.createFixedProductMarketMaker(
				address(s.conditionalTokens),
				collateralToken,
				conditionIDs,
				fee
			);
	}

	function _setupMarket(
		RouterBase.Storage storage s,
		uint256 marketID,
		address marketAddress,
		bytes32 questionID,
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) private {
		uint256[] memory positionIDs = _calculatePositionIDs(
			s,
			conditionID,
			outcomeSlotCount,
			collateralToken
		);
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		s.markets[marketID] = Structs.Market(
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
		s.conditionalTokens.setApprovalForAll(marketAddress, true);
	}

	function _calculatePositionIDs(
		RouterBase.Storage storage s,
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) private view returns (uint256[] memory positionIDs) {
		positionIDs = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			bytes32 collectionID = s.conditionalTokens.getCollectionId(
				bytes32(0),
				conditionID,
				uint256(1) << i
			);

			positionIDs[i] = s.conditionalTokens.getPositionId(
				IERC20(collateralToken),
				collectionID
			);
		}
		return positionIDs;
	}

	function _prepareCondition(
		RouterBase.Storage storage s,
		bytes32 questionID,
		uint256 outcomeSlotCount
	) private returns (bytes32 conditionID) {
		s.conditionalTokens.prepareCondition(
			address(this),
			questionID,
			outcomeSlotCount
		);
		return
			s.conditionalTokens.getConditionId(
				address(this),
				questionID,
				outcomeSlotCount
			);
	}
}
