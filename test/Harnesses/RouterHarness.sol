// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.27;

import {FPMMRouterV2} from "src/FPMMRouterV2.sol";
import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {TradingManagerLib} from "src/libraries/managers/TradingManagerLib.sol";
import {LiquidityManagerLib} from "src/libraries/managers/LiquidityManagerLib.sol";
import {MarketsStorage, Market} from "src/libraries/storages/MarketsStorage.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";
import {
	IFixedProductMarketMakerFactory
} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {Base, BaseStorage} from "src/Base.sol";

contract RouterHarness is FPMMRouterV2 {
	constructor() {}

	function initializeForTest(
		address initialOwner,
		address _addressesProvider
	) public initializer {
		BaseStorage.Storage storage s = BaseStorage.getBaseStorage();
		s.addressesProvider = _addressesProvider;
		super.initialize(initialOwner);
	}

	function validateBuyParams(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 optionID
	) public view {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		if (investmentAmount == 0) revert Base.ZeroAmount();
		if (s.markets[marketID].marketAddress == address(0)) {
			revert Errors.MarketDoesNotExist();
		}
		if (s.markets[marketID].positionIDs.length <= optionID) {
			revert Errors.InvalidOptionID();
		}
	}

	function validateSellParams(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 optionID
	) public view {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		Market storage market = s.markets[marketID];

		if (sharesToSell == 0) revert Base.ZeroAmount();
		if (market.marketAddress == address(0)) {
			revert Errors.MarketDoesNotExist();
		}
		if (market.positionIDs.length <= optionID) {
			revert Errors.InvalidOptionID();
		}
	}

	function executeBuy(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 optionID,
		uint256 minSharesToBuy,
		address buyer
	) public returns (uint256) {
		return
			TradingManagerLib.buyShares(
				_getAddressesProvider(),
				marketID,
				investmentAmount,
				optionID,
				minSharesToBuy,
				buyer
			);
	}

	function executeSell(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 optionID,
		uint256 returnAmount,
		address seller
	) public returns (uint256) {
		return
			TradingManagerLib.sellShares(
				_getAddressesProvider(),
				marketID,
				sharesToSell,
				optionID,
				returnAmount,
				seller
			);
	}

	function createMarketContract(
		address COLLATERAL_TOKEN,
		bytes32 conditionID,
		uint256 fee
	) public returns (address) {
		IFixedProductMarketMakerFactory factory = IFixedProductMarketMakerFactory(
			_getAddressesProvider().getFactory()
		);
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;
		return
			factory.createFixedProductMarketMaker(
				_getAddressesProvider().getConditionalTokens(),
				COLLATERAL_TOKEN,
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
		address COLLATERAL_TOKEN
	) public {
		MarketsStorage.Storage storage s = MarketsStorage.getMarketsStorage();
		uint256[] memory positionIDs = calculatePositionIDs(
			conditionID,
			outcomeSlotCount,
			COLLATERAL_TOKEN
		);

		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		s.markets[marketID] = Market(
			marketAddress,
			marketID,
			questionID,
			positionIDs,
			conditionIDs,
			COLLATERAL_TOKEN,
			false,
			false
		);

		IERC20(COLLATERAL_TOKEN).approve(marketAddress, type(uint256).max);
		IConditionalTokens(_getAddressesProvider().getConditionalTokens()).setApprovalForAll(
			marketAddress,
			true
		);
	}

	function calculatePositionIDs(
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address COLLATERAL_TOKEN
	) public view returns (uint256[] memory positionIDs) {
		positionIDs = new uint256[](outcomeSlotCount);
		uint256 i;
		while (i < outcomeSlotCount) {
			positionIDs[i] = IConditionalTokens(_getAddressesProvider().getConditionalTokens())
				.getPositionId(
					IERC20(COLLATERAL_TOKEN),
					IConditionalTokens(_getAddressesProvider().getConditionalTokens())
						.getCollectionId(bytes32(0), conditionID, uint256(1) << i)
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
		address COLLATERAL_TOKEN
	) public {
		LiquidityManagerLib._addInitialLiquidity(
			marketID,
			collateralAmount,
			outcomeSlotCount,
			COLLATERAL_TOKEN
		);
	}

	function calcCollateralForLPShares(
		uint256 marketID,
		uint256 lpShares
	) public view returns (uint256) {
		return UtilsLib.calcCollateralForLPShares(marketID, lpShares);
	}
}
