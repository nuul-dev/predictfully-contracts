// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.24;

import {FPMMRouterV2} from "src/FPMMRouterV2.sol";
import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {TradingManagerLib} from "src/libraries/TradingManagerLib.sol";
import {LiquidityManagerLib} from "src/libraries/LiquidityManagerLib.sol";
import {Structs} from "src/interfaces/Structs.sol";
import {Errors} from "src/interfaces/Errors.sol";
import {IWhitelist} from "lib/helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/external/IVault.sol";
import {
	IFixedProductMarketMakerFactory
} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {
	IConditionalTokens
} from "src/interfaces/external/IConditionalTokens.sol";

contract RouterHarness is FPMMRouterV2 {
	constructor(
		address _factory,
		address _conditionalTokens,
		address _points
	) FPMMRouterV2(_factory, _conditionalTokens, _points) {}

	function initializeForTest(
		address initialOwner,
		address _whitelistAddress,
		address _vaultAddress,
		address _factory,
		address _conditionalTokens,
		address _pointsAddress
	) public initializer {
		super.initialize(initialOwner);
		s.whitelist = IWhitelist(_whitelistAddress);
		s.vault = IVault(_vaultAddress);
		s.factory = IFixedProductMarketMakerFactory(_factory);
		s.conditionalTokens = IConditionalTokens(_conditionalTokens);
		s.pointsAddress = _pointsAddress;
	}

	function validateBuyParams(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex
	) public view {
		if (investmentAmount == 0) revert Errors.ZeroAmount();
		if (s.markets[marketID].marketAddress == address(0))
			revert Errors.MarketDoesNotExist();
		if (s.markets[marketID].positionIDs.length <= outcomeIndex)
			revert Errors.InvalidOutcomeIndex();
	}

	function validateSellParams(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) public view {
		if (outcomeTokensToSell == 0) revert Errors.ZeroAmount();
		if (s.markets[marketID].marketAddress == address(0))
			revert Errors.MarketDoesNotExist();
		if (s.markets[marketID].positionIDs.length <= outcomeIndex)
			revert Errors.InvalidOutcomeIndex();
	}

	function executeBuy(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) public returns (uint256) {
		return
			TradingManagerLib.buyOutcomeTokens(
				s,
				marketID,
				investmentAmount,
				outcomeIndex,
				minOutcomeTokensToBuy,
				buyer
			);
	}

	function executeSell(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) public returns (uint256) {
		return
			TradingManagerLib.sellOutcomeTokens(
				s,
				marketID,
				outcomeTokensToSell,
				outcomeIndex,
				returnAmount,
				seller
			);
	}

	function createMarketContract(
		address collateralToken,
		bytes32 conditionID,
		uint256 fee
	) public returns (address) {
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

	function setupMarket(
		uint256 marketID,
		address marketAddress,
		bytes32 questionID,
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) public {
		uint256[] memory positionIDs = calculatePositionIDs(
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

	function calculatePositionIDs(
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) public view returns (uint256[] memory positionIDs) {
		positionIDs = new uint256[](outcomeSlotCount);
		uint256 i;
		while (i < outcomeSlotCount) {
			positionIDs[i] = s.conditionalTokens.getPositionId(
				IERC20(collateralToken),
				s.conditionalTokens.getCollectionId(
					bytes32(0),
					conditionID,
					uint256(1) << i
				)
			);
			unchecked {
				++i;
			}
		}
	}

	function addInitialLiquidity(
		uint256 marketID,
		uint256 collateralAmount,
		uint256 outcomeSlotCount,
		address collateralToken
	) public {
		LiquidityManagerLib._addInitialLiquidity(
			s,
			marketID,
			collateralAmount,
			outcomeSlotCount,
			collateralToken
		);
	}
}
