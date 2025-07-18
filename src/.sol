// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/interfaces/IERC20.sol";
import "./interfaces/IConditionalTokens.sol";
import "./interfaces/IFixedProductMarketMakerFactory.sol";
import "./interfaces/IFixedProductMarketMaker.sol";
import "./interfaces/IFPMMRouter.sol";
import "./interfaces/IRewarder.sol";
import "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin-contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin-contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

import "forge-std/console.sol";

/**
 * @title FPMMRouter
 * @dev A router contract to simplify interaction with FixedProductMarketMaker
 */
contract FPMMRouter is IFPMMRouter, OwnableUpgradeable, UUPSUpgradeable {
	IFixedProductMarketMakerFactory constant FACTORY =
		IFixedProductMarketMakerFactory(
			0xA0bEf6Bdb7E432be208dCbc1Dc80A8734F05Ba40
		);
	IConditionalTokens constant CONDITIONAL_TOKENS =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);

	address public constant POINTS_ADDRESS =
		0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38;

	address public constant REWARDER =
		0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716;

	IRewarder public constant REWARDER_CONTRACT = IRewarder(REWARDER);

	mapping(uint256 => address) public markets;
	mapping(uint256 => uint256[]) public marketPositionIds; // Store position IDs for each market
	mapping(uint256 => bytes32[]) public marketConditionIds; // Store condition IDs for each market
	uint256 public marketCount;

	constructor() {
		// Constructor implementation
	}

	function initialize(address _owner) public initializer {
		__Ownable_init(_owner);
		__UUPSUpgradeable_init();

		CONDITIONAL_TOKENS.setApprovalForAll(REWARDER, true);

		whitelist.push(_owner);
	}

	/**
	 * @dev Adds liquidity to a market
	 * @param marketId The ID of the market
	 * @param fundingAmount Amount of collateral tokens to add
	 * @param distributionHint Initial distribution hint (only needed for first funding)
	 * @param collateralToken The address of the collateral token
	 * @return sharesMinted Amount of shares minted
	 */
	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] memory distributionHint,
		address collateralToken
	) public onlyWhenActive(marketId) returns (uint256 sharesMinted) {
		if (fundingAmount == 0) revert ZeroAmount();
		if (distributionHint.length > 2) revert InvalidDistributionHintLength();

		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		uint256 balanceBefore = fpmm.balanceOf(address(this));

		IERC20(collateralToken).transferFrom(
			msg.sender,
			address(this),
			fundingAmount
		);

		// Add funding - we need to pass the array directly to avoid conversion issues
		fpmm.addFunding(fundingAmount, distributionHint);

		// Calculate shares minted
		uint256 balanceAfter = fpmm.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		// Transfer LP tokens to the user
		fpmm.transfer(msg.sender, sharesMinted);

		emit LiquidityAdded(marketId, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	/**
	 * @dev Removes liquidity from a market
	 * @param marketId The ID of the market
	 * @param sharesToBurn Amount of pool shares to burn
	 */
	function removeLiquidity(uint256 marketId, uint256 sharesToBurn) external {
		if (sharesToBurn == 0) revert ZeroAmount();

		address market = markets[marketId];
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		require(
			fpmm.balanceOf(msg.sender) >= sharesToBurn,
			"Insufficient LP tokens"
		);

		fpmm.transferFrom(msg.sender, address(this), sharesToBurn);

		IERC20 collateralToken = fpmm.collateralToken();
		uint256 collateralBefore = collateralToken.balanceOf(address(this));

		fpmm.removeFundingToCollateral(sharesToBurn);

		uint256 collateralAfter = collateralToken.balanceOf(address(this));
		uint256 collateralReceived = collateralAfter - collateralBefore;

		require(
			collateralToken.transfer(msg.sender, collateralReceived),
			"Collateral transfer failed"
		);

		emit LiquidityRemoved(marketId, sharesToBurn);
	}

	/**
	 * @dev Claims winnings from a market
	 * @param marketId The ID of the market
	 * @param outcomeIndex Index of the outcome to claim
	 * @param collateralToken The address of the collateral token
	 */
	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address collateralToken
	) external {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		// IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		bytes32[] memory conditionIds = marketConditionIds[marketId];
		uint256[] memory positionIds = marketPositionIds[marketId];

		if (!isMarketClosed(marketId)) revert MarketNotClosed();

		uint userBalance = CONDITIONAL_TOKENS.balanceOf(
			msg.sender,
			positionIds[outcomeIndex]
		);
		if (userBalance == 0) revert ZeroAmount();

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			userBalance
		);

		uint[] memory indexSets = new uint[](1);
		indexSets[0] = 1 << outcomeIndex;

		CONDITIONAL_TOKENS.redeemPositions(
			IERC20(collateralToken),
			bytes32(0),
			conditionIds[0],
			indexSets
		);

		uint collateralAmount = IERC20(collateralToken).balanceOf(
			address(this)
		);
		REWARDER_CONTRACT.withdraw(collateralAmount);
	}

	/**
	 * @dev Buys outcome tokens from a market
	 * @param marketId The ID of the market
	 * @param investmentAmount Amount of collateral to invest
	 * @param outcomeIndex Index of the outcome to buy
	 * @param minOutcomeTokensToBuy Minimum acceptable amount of outcome tokens
	 * @param buyer The address of the buyer
	 * @return outcomeTokensBought Amount of outcome tokens bought
	 */
	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	)
		external
		virtual
		onlyWhenActive(marketId)
		returns (uint256 outcomeTokensBought)
	{
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (investmentAmount == 0) revert ZeroAmount();
		if (isMarketClosed(marketId)) revert MarketClosed();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		outcomeTokensBought = fpmm.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		if (outcomeTokensBought < minOutcomeTokensToBuy)
			revert SlippageTooHigh();

		IERC20(POINTS_ADDRESS).approve(
			address(REWARDER_CONTRACT),
			investmentAmount
		);

		REWARDER_CONTRACT.decreaseBalancesOnBuy(
			buyer,
			address(this),
			investmentAmount,
			outcomeTokensBought,
			marketId,
			outcomeIndex
		);

		IERC20(POINTS_ADDRESS).approve(market, investmentAmount);

		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		CONDITIONAL_TOKENS.safeTransferFrom(
			address(this),
			REWARDER,
			positionIds[outcomeIndex],
			outcomeTokensBought,
			""
		);

		emit TokensBought(
			marketId,
			outcomeIndex,
			investmentAmount,
			outcomeTokensBought
		);
	}

	/**
	 * @dev Sells outcome tokens to a market
	 * @param marketId The ID of the market
	 * @param returnAmount Amount of collateral to receive back
	 * @param outcomeIndex Index of the outcome to sell
	 * @param maxOutcomeTokensToSell Maximum amount of outcome tokens to sell
	 * @param seller The address of the seller
	 * @return outcomeTokensSold Amount of outcome tokens sold
	 */
	function sellOutcomeTokens(
		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell,
		address seller
	)
		external
		virtual
		onlyWhenActive(marketId)
		onlyWhitelisted
		returns (uint256 outcomeTokensSold)
	{
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (returnAmount == 0) revert ZeroAmount();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		uint256 estimatedTokensToSell = fpmm.calcSellAmount(
			returnAmount,
			outcomeIndex
		);

		if (estimatedTokensToSell > maxOutcomeTokensToSell)
			revert SlippageTooHigh();

		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		uint256 routerInitBalance = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			estimatedTokensToSell
		);

		uint256 routerBalanceAfter = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, maxOutcomeTokensToSell);

		uint256 routerBalanceFinal = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		outcomeTokensSold = _transferExcessOutcomeTokens(
			routerInitBalance,
			routerBalanceAfter,
			routerBalanceFinal,
			positionIds[outcomeIndex]
		);

		REWARDER_CONTRACT.increaseBalancesOnSell(
			seller,
			returnAmount,
			outcomeTokensSold,
			marketId,
			outcomeIndex
		);

		emit TokensSold(
			marketId,
			outcomeIndex,
			outcomeTokensSold,
			returnAmount
		);

		return outcomeTokensSold;
	}

	function _transferExcessOutcomeTokens(
		uint256 balanceBefore,
		uint256 balanceAfter,
		uint256 balanceFinal,
		uint256 positionId
	) internal returns (uint256 excessTokens) {
		excessTokens = 0;

		if (balanceAfter >= balanceFinal) {
			excessTokens = balanceAfter - balanceFinal;
		}

		if (balanceFinal > balanceBefore) {
			CONDITIONAL_TOKENS.safeTransferFrom(
				address(this),
				address(REWARDER_CONTRACT),
				positionIds,
				excessTokens,
				""
			);
		}
	}

	function getOutcomePrices(
		uint256 marketId
	) public view returns (uint256[] memory) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		uint256[] memory poolBalances = fpmm.getPoolBalances();
		uint256[] memory prices = new uint256[](poolBalances.length);

		uint totalLiquidity = 0;
		for (uint i = 0; i < poolBalances.length; i++) {
			totalLiquidity = totalLiquidity + poolBalances[i];
		}

		for (uint i = 0; i < poolBalances.length; i++) {
			prices[i] =
				((totalLiquidity - poolBalances[i]) * 1e18) /
				totalLiquidity;
		}

		return prices;
	}

	function getOutcomePrices(
		uint256[] memory marketIds
	) public view returns (MarketPrices[] memory marketPrices) {
		if (marketIds.length == 0) revert ZeroAmount();
		for (uint256 i = 0; i < marketIds.length; i++) {
			uint256 marketId = marketIds[i];

			uint256[] memory prices = getOutcomePrices(marketId);

			marketPrices[i] = MarketPrices(marketId, prices);
		}
	}

	function getPositionIds(
		uint256 marketId
	) public view returns (uint256[] memory positionIds) {
		positionIds = marketPositionIds[marketId];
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

		return marketAddress;
	}

	/**
	 * @dev Checks if a market is closed
	 * @param marketId The ID of the market
	 * @return isMarketClosed True if the market is closed, false otherwise
	 */
	function isMarketClosed(uint256 marketId) public view returns (bool) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		bytes32[] memory conditionIds = marketConditionIds[marketId];

		for (uint256 i = 0; i < conditionIds.length; i++) {
			uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
				conditionIds[i]
			);
			if (outcomeSlotCount == 0) {
				return false;
			}

			uint256 denominator = CONDITIONAL_TOKENS.payoutDenominator(
				conditionIds[i]
			);
			if (denominator == 0) {
				return false;
			}
		}
		return true;
	}

	/**
	 * @dev Creates a new prediction market
	 * @param collateralToken The address of the collateral token
	 * @param collateralAmount The amount of collateral to be added to the market
	 * @param fee The fee (in 10^18 format, where 1 = 100%)
	 * @param oracle The address of the oracle
	 * @param questionId The question ID
	 * @param outcomeSlotCount The number of outcome slots
	 * @return marketId The ID of the created market
	 */
	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		address oracle,
		bytes32 questionId,
		uint256 outcomeSlotCount
	) external onlyWhitelisted returns (uint256 marketId) {
		if (collateralToken == address(0) || oracle == address(0))
			revert ZeroAddress();
		if (questionId == 0) revert InvalidQuestionId();
		if (outcomeSlotCount <= 1) revert InvalidOutcomeSlotCount();

		bytes32[] memory conditionIds;
		address marketAddress;
		(conditionIds, marketAddress, marketId) = _createMarket(
			collateralToken,
			collateralAmount,
			fee,
			oracle,
			questionId,
			outcomeSlotCount
		);

		_storeMarketData(marketId, marketAddress, conditionIds);

		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		CONDITIONAL_TOKENS.setApprovalForAll(marketAddress, true);
		if (collateralAmount > 0) {
			uint256[] memory distributionHint = new uint256[](outcomeSlotCount);

			uint256 equalShare = 100 / outcomeSlotCount;
			for (uint256 i = 0; i < outcomeSlotCount; i++) {
				distributionHint[i] = equalShare;
			}

			addLiquidity(
				marketId,
				collateralAmount,
				distributionHint,
				collateralToken
			);
		}
		emit MarketCreated(marketId, marketAddress, conditionIds);
	}

	function _createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		address oracle,
		bytes32 questionId,
		uint256 outcomeSlotCount
	)
		internal
		returns (
			bytes32[] memory conditionIds,
			address marketAddress,
			uint256 marketId
		)
	{
		CONDITIONAL_TOKENS.prepareCondition(
			oracle,
			questionId,
			outcomeSlotCount
		);
		conditionIds[0] = CONDITIONAL_TOKENS.getConditionId(
			oracle,
			questionId,
			outcomeSlotCount
		);

		marketAddress = FACTORY.createFixedProductMarketMaker(
			address(CONDITIONAL_TOKENS),
			collateralToken,
			conditionIds,
			fee
		);

		marketId = marketCount;
		markets[marketId] = marketAddress;
	}

	function _storeMarketData(
		uint256 marketId,
		address marketAddress,
		bytes32[] memory conditionIds
	) internal {
		bytes32 conditionId = conditionIds[0];
		uint256[] memory positionIds = new uint256[](outcomeSlotCount);

		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			// Calculate collection ID for each outcome
			uint256[] memory partition = new uint256[](1);
			partition[0] = 1 << i; // Binary representation of outcome (1, 2, 4, 8, etc.)

			bytes32 collectionId = CONDITIONAL_TOKENS.getCollectionId(
				bytes32(0), // parent collection (empty for root)
				conditionId,
				partition[0]
			);

			positionIds[i] = CONDITIONAL_TOKENS.getPositionId(
				IERC20(collateralToken),
				collectionId
			);
		}

		marketPositionIds[marketId] = positionIds;
		marketConditionIds[marketId] = conditionIds;
		marketCount++;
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

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		feeAmount = fpmm.feesWithdrawableBy(address(this));

		if (feeAmount > 0) {
			fpmm.withdrawFees(address(this));
		}

		return feeAmount;
	}

	function _authorizeUpgrade(
		address newImplementation
	) internal override onlyOwner {}
}
