// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./interfaces/IERC20.sol";
import "./interfaces/IConditionalTokens.sol";
import "./interfaces/IFixedProductMarketMakerFactory.sol";
import "./interfaces/IFixedProductMarketMaker.sol";
import "./interfaces/IFPMMHelper.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title FPMMHelper
 * @dev A helper contract to simplify interaction with FixedProductMarketMaker
 */
contract FPMMHelper is IFPMMHelper, Ownable {
	IFixedProductMarketMakerFactory public immutable factory;
	IConditionalTokens public immutable conditionalTokens;

	mapping(uint256 => address) public markets;
	uint256 public marketCount;

	constructor(
		address _factory,
		address _conditionalTokens
	) Ownable(msg.sender) {
		factory = IFixedProductMarketMakerFactory(_factory);
		conditionalTokens = IConditionalTokens(_conditionalTokens);
	}

	function getConditionId(
		address oracle,
		bytes32 questionId,
		uint outcomeSlotCount
	) internal pure returns (bytes32) {
		return
			keccak256(abi.encodePacked(oracle, questionId, outcomeSlotCount));
	}
	/**
	 * @dev Creates a new prediction market
	 * @param collateralToken The address of the collateral token
	 * @param fee The fee (in 10^18 format, where 1 = 100%)
	 * @param oracle The address of the oracle
	 * @param questionId The question ID
	 * @param outcomeSlotCount The number of outcome slots
	 * @return marketId The ID of the created market
	 */
	function createMarket(
		address collateralToken,
		uint256 fee,
		address oracle,
		bytes32 questionId,
		uint256 outcomeSlotCount
	) external onlyOwner returns (uint256 marketId) {
		if (collateralToken == address(0)) revert ZeroAddress();
		conditionalTokens.prepareCondition(
			oracle,
			questionId,
			outcomeSlotCount
		);
		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = conditionalTokens.getConditionId(
			oracle,
			questionId,
			outcomeSlotCount
		);

		address marketAddress = factory.createFixedProductMarketMaker(
			address(conditionalTokens),
			collateralToken,
			conditionIds,
			fee
		);

		marketId = marketCount;
		markets[marketId] = marketAddress;
		marketCount++;

		emit MarketCreated(marketId, marketAddress, conditionIds);
	}

	function simpleCreateMarket(
		string memory questionText,
		uint256 outComeSlots,
		uint256 fee
	) external onlyOwner {}

	/**
	 * @dev Adds liquidity to a market
	 * @param marketId The ID of the market
	 * @param fundingAmount Amount of collateral tokens to add
	 * @param distributionHint Initial distribution hint (only needed for first funding)
	 * @return sharesMinted Amount of shares minted
	 */
	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] calldata distributionHint
	) external virtual returns (uint256 sharesMinted) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

		// Get collateral token address
		address collateralToken;

		// Unfortunately we need assembly to access the collateralToken slot
		// This is a workaround due to version differences
		assembly {
			// The collateralToken slot in FixedProductMarketMaker is at index 1
			let slot := sload(add(market, 32))
			collateralToken := slot
		}

		uint256 balanceBefore = fpMM.balanceOf(address(this));

		// Approve collateral token transfer
		IERC20(collateralToken).approve(market, fundingAmount);

		// Add funding
		fpMM.addFunding(fundingAmount, distributionHint);

		// Calculate shares minted
		uint256 balanceAfter = fpMM.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		emit LiquidityAdded(marketId, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	/**
	 * @dev Removes liquidity from a market
	 * @param marketId The ID of the market
	 * @param sharesToBurn Amount of pool shares to burn
	 * @return amounts Array of outcome token amounts returned
	 */
	function removeLiquidity(
		uint256 marketId,
		uint256 sharesToBurn
	) external returns (uint256[] memory amounts) {
		address market = markets[marketId];

		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

		// Get pool balances before removing liquidity
		uint256[] memory balancesBefore = fpMM.getPoolBalances();
		amounts = new uint256[](balancesBefore.length);

		// Remove funding
		fpMM.removeFunding(sharesToBurn);

		// Calculate amounts returned
		uint256[] memory balancesAfter = fpMM.getPoolBalances();
		for (uint256 i = 0; i < balancesBefore.length; i++) {
			amounts[i] = balancesBefore[i] - balancesAfter[i];
		}

		emit LiquidityRemoved(marketId, sharesToBurn, amounts);

		return amounts;
	}

	/**
	 * @dev Buys outcome tokens from a market
	 * @param marketId The ID of the market
	 * @param investmentAmount Amount of collateral to invest
	 * @param outcomeIndex Index of the outcome to buy
	 * @param minOutcomeTokensToBuy Minimum acceptable amount of outcome tokens
	 * @return outcomeTokensBought Amount of outcome tokens bought
	 */
	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy
	) external virtual returns (uint256 outcomeTokensBought) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (investmentAmount == 0) revert ZeroAmount();

		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

		// Calculate outcome tokens to buy
		outcomeTokensBought = fpMM.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		if (outcomeTokensBought < minOutcomeTokensToBuy)
			revert SlippageTooHigh();

		// Get collateral token address
		address collateralToken;
		assembly {
			// The collateralToken slot in FixedProductMarketMaker is at index 1
			let slot := sload(add(market, 32))
			collateralToken := slot
		}

		// Approve collateral token transfer
		IERC20(collateralToken).approve(market, investmentAmount);

		// Buy tokens
		fpMM.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		emit TokensBought(
			marketId,
			outcomeIndex,
			investmentAmount,
			outcomeTokensBought
		);

		return outcomeTokensBought;
	}

	/**
	 * @dev Sells outcome tokens to a market
	 * @param marketId The ID of the market
	 * @param returnAmount Amount of collateral to receive back
	 * @param outcomeIndex Index of the outcome to sell
	 * @param maxOutcomeTokensToSell Maximum amount of outcome tokens to sell
	 * @return outcomeTokensSold Amount of outcome tokens sold
	 */
	function sellOutcomeTokens(
		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell
	) external virtual returns (uint256 outcomeTokensSold) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (returnAmount == 0) revert ZeroAmount();

		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

		// Calculate outcome tokens to sell
		outcomeTokensSold = fpMM.calcSellAmount(returnAmount, outcomeIndex);
		if (outcomeTokensSold > maxOutcomeTokensToSell)
			revert SlippageTooHigh();

		// Sell tokens
		fpMM.sell(returnAmount, outcomeIndex, maxOutcomeTokensToSell);

		emit TokensSold(
			marketId,
			outcomeIndex,
			outcomeTokensSold,
			returnAmount
		);

		return outcomeTokensSold;
	}

	/**
	 * @dev Withdraws accumulated fees from a market
	 * @param marketId The ID of the market
	 * @return feeAmount Amount of fees withdrawn
	 */
	function withdrawMarketFees(
		uint256 marketId
	) external onlyOwner returns (uint256 feeAmount) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

		// Check withdrawable fees
		feeAmount = fpMM.feesWithdrawableBy(address(this));

		// Withdraw fees
		if (feeAmount > 0) {
			fpMM.withdrawFees(address(this));
		}

		return feeAmount;
	}

	/**
	 * @dev Gets market information
	 * @param marketId The ID of the market
	 * @return marketAddress The address of the market
	 */
	function getMarketAddress(
		uint256 marketId
	) external view returns (address marketAddress) {
		marketAddress = markets[marketId];
		if (marketAddress == address(0)) revert ZeroAddress();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(marketAddress);

		return marketAddress;
	}
}
