// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.24;

import {FPMMRouterV2} from "src/FPMMRouterV2.sol";
import {
	IFixedProductMarketMaker
} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {
	IFixedProductMarketMakerFactory
} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {
	IConditionalTokens
} from "src/interfaces/external/IConditionalTokens.sol";

contract RouterHarness is FPMMRouterV2 {
	IFixedProductMarketMakerFactory private immutable FACTORY_MOCK;
	IConditionalTokens private immutable CONDITIONAL_TOKENS_MOCK;
	address private immutable POINTS_ADDRESS_MOCK;

	constructor(
		address _factory,
		address _conditionalTokens,
		address _points
	) FPMMRouterV2(_factory, _conditionalTokens, _points) {
		FACTORY_MOCK = IFixedProductMarketMakerFactory(_factory);
		CONDITIONAL_TOKENS_MOCK = IConditionalTokens(_conditionalTokens);
		POINTS_ADDRESS_MOCK = _points;
	}

	function validateBuyParams(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex
	) public view notZeroAmount(investmentAmount) {
		address market = markets[marketID].marketAddress;
		require(market != address(0), MarketDoesNotExist());
		require(
			markets[marketID].positionIDs.length > outcomeIndex,
			InvalidOutcomeIndex()
		);
	}

	function validateSellParams(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) public view notZeroAmount(outcomeTokensToSell) existingMarket(marketID) {
		require(
			markets[marketID].positionIDs.length > outcomeIndex,
			InvalidOutcomeIndex()
		);
	}

	function executeBuy(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) public returns (uint256 outcomeTokensBought) {
		address market = markets[marketID].marketAddress;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		outcomeTokensBought = fpmm.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		require(
			(outcomeTokensBought >= minOutcomeTokensToBuy),
			SlippageTooHigh()
		);

		markets[marketID].users.push(buyer);

		IERC20 collateralToken = fpmm.collateralToken();
		collateralToken.approve(address(VAULT_CONTRACT), investmentAmount);

		VAULT_CONTRACT.decreaseBalancesOnBuy(
			buyer,
			address(this),
			markets[marketID].collateralToken,
			investmentAmount,
			outcomeTokensBought,
			marketID,
			outcomeIndex
		);

		collateralToken.approve(market, investmentAmount);
		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		CONDITIONAL_TOKENS_MOCK.safeTransferFrom(
			address(this),
			address(VAULT_CONTRACT),
			markets[marketID].positionIDs[outcomeIndex],
			outcomeTokensBought,
			""
		);
	}

	function executeSell(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) public returns (uint256 outcomeTokensSold) {
		uint256[] memory positionIDs = markets[marketID].positionIDs;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(
			markets[marketID].marketAddress
		);
		address collateralToken = markets[marketID].collateralToken;

		uint256 routerBalanceBefore = CONDITIONAL_TOKENS_MOCK.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		VAULT_CONTRACT.transferOutcomeTokens(
			address(this),
			positionIDs[outcomeIndex],
			outcomeTokensToSell
		);

		uint256 routerBalanceAfter = CONDITIONAL_TOKENS_MOCK.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, outcomeTokensToSell);

		uint256 routerBalanceFinal = CONDITIONAL_TOKENS_MOCK.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		outcomeTokensSold = routerBalanceAfter >= routerBalanceFinal
			? routerBalanceAfter - routerBalanceFinal
			: 0;

		if (routerBalanceFinal > routerBalanceBefore) {
			CONDITIONAL_TOKENS_MOCK.safeTransferFrom(
				address(this),
				address(VAULT_CONTRACT),
				positionIDs[outcomeIndex],
				routerBalanceFinal - routerBalanceBefore,
				""
			);
		}

		IERC20(collateralToken).approve(address(VAULT_CONTRACT), returnAmount);
		VAULT_CONTRACT.increaseBalancesOnSell(
			seller,
			markets[marketID].collateralToken,
			returnAmount,
			outcomeTokensSold,
			marketID,
			outcomeIndex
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
			FACTORY_MOCK.createFixedProductMarketMaker(
				address(CONDITIONAL_TOKENS_MOCK),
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
		uint256[] memory positionIDs = _calculatePositionIDs(
			conditionID,
			outcomeSlotCount,
			collateralToken
		);
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;

		markets[marketID] = Market(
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
		CONDITIONAL_TOKENS_MOCK.setApprovalForAll(marketAddress, true);
	}

	function addInitialLiquidity(
		uint256 marketID,
		uint256 collateralAmount,
		uint256 outcomeSlotCount,
		address collateralToken
	) public {
		uint256[] memory distributionHint = new uint256[](outcomeSlotCount);
		uint256 equalShare = 100 / outcomeSlotCount;
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			distributionHint[i] = equalShare;
		}
		addLiquidity(
			marketID,
			collateralAmount,
			distributionHint,
			collateralToken
		);
	}
}
