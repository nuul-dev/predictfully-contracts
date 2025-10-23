// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IConditionalTokens} from "./interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMakerFactory} from "./interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IFixedProductMarketMaker} from "./interfaces/external/IFixedProductMarketMaker.sol";
import {IFPMMRouterV2} from "./interfaces/IFPMMRouterV2.sol";
import {IRewarder} from "./interfaces/external/IRewarder.sol";
import {IWhitelist} from "lib/helpers/src/interfaces/IWhitelist.sol";
import {ERC1155ReceiverSupporter} from "lib/helpers/src/ERC1155ReceiverSupporter.sol";

/**
 * @title FPMMRouterV2
 */
contract FPMMRouterV2 is IFPMMRouterV2, ERC1155ReceiverSupporter {
	IFixedProductMarketMakerFactory private immutable FACTORY;
	IConditionalTokens private immutable CONDITIONAL_TOKENS;
	address private immutable POINTS_ADDRESS;

	IWhitelist public whitelist;

	IRewarder public REWARDER_CONTRACT;

	// mapping(uint256 => address) public marketIds;
	mapping(uint256 => Market) public markets;
	uint256 public marketCount;

	modifier onlyWhenActive(uint256 marketId) {
		require(!markets[marketId].isClosed, MarketAlreadyClosed());
		_;
	}

	modifier onlyWhenClosed(uint256 marketId) {
		require(markets[marketId].isClosed, MarketNotClosed());
		_;
	}

	modifier onlyWhitelisted() {
		require(whitelist.isWhitelisted(msg.sender), NotWhitelisted());
		_;
	}
	modifier notZeroAddress(address _address) {
		require(_address != address(0), ZeroAddress());
		_;
	}

	modifier notZeroAmount(uint256 amount) {
		require(amount > 0, ZeroAmount());
		_;
	}

	modifier existingMarket(uint256 marketId) {
		require(
			markets[marketId].marketAddress != address(0),
			MarketDoesNotExist()
		);
		_;
	}

	constructor(
		address _factory,
		address _conditionalTokens,
		address _pointsAddress
	) {
		FACTORY = IFixedProductMarketMakerFactory(_factory);
		CONDITIONAL_TOKENS = IConditionalTokens(_conditionalTokens);
		POINTS_ADDRESS = _pointsAddress;
		_disableInitializers();
	}

	function initialize(
		address _owner,
		address _whitelistAddress,
		address _rewarderAddress
	) public initializer {
		super.initialize(_owner);
		whitelist = IWhitelist(_whitelistAddress);
		REWARDER_CONTRACT = IRewarder(_rewarderAddress);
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
	)
		public
		onlyWhenActive(marketId)
		notZeroAmount(fundingAmount)
		returns (uint256 sharesMinted)
	{
		require(distributionHint.length <= 2, InvalidDistributionHintLength());

		address market = markets[marketId].marketAddress;
		require(market != address(0), MarketDoesNotExist());

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		uint256 balanceBefore = fpmm.balanceOf(address(this));

		IERC20(collateralToken).transferFrom(
			msg.sender,
			address(this),
			fundingAmount
		);

		fpmm.addFunding(fundingAmount, distributionHint);

		uint256 balanceAfter = fpmm.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		fpmm.transfer(msg.sender, sharesMinted);

		emit LiquidityAdded(marketId, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	/**
	 * @dev Removes liquidity from a market
	 * @param marketId The ID of the market
	 * @param sharesToBurn Amount of pool shares to burn
	 */
	function removeLiquidity(
		uint256 marketId,
		uint256 sharesToBurn
	) external notZeroAmount(sharesToBurn) {
		address market = markets[marketId].marketAddress;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		require(
			fpmm.balanceOf(msg.sender) >= sharesToBurn,
			InsufficientBalance()
		);

		fpmm.transferFrom(msg.sender, address(this), sharesToBurn);

		uint256 collateralBefore = IERC20(POINTS_ADDRESS).balanceOf(
			address(this)
		);

		fpmm.removeFundingToCollateral(sharesToBurn);

		uint256 collateralAfter = IERC20(POINTS_ADDRESS).balanceOf(
			address(this)
		);
		uint256 collateralReceived = collateralAfter - collateralBefore;

		require(
			IERC20(POINTS_ADDRESS).transfer(msg.sender, collateralReceived),
			TransferFailed()
		);

		emit LiquidityRemoved(marketId, sharesToBurn);
	}

	/**
	 * @dev Claims winnings from a market
	 * @param marketId The ID of the market
	 * @param outcomeIndex Index of the outcome to claim
	 * @param user The address of the user
	 */
	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address user
	)
		public
		onlyWhenClosed(marketId)
		notZeroAddress(markets[marketId].marketAddress)
	{
		bytes32[] memory conditionIds = markets[marketId].conditionIds;
		uint256[] memory positionIds = markets[marketId].positionIds;

		uint256[10] memory userBalance = REWARDER_CONTRACT
			.getUserMarketOutcomeTokens(user, marketId);
		if (userBalance[outcomeIndex] == 0) return;

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			userBalance[outcomeIndex]
		);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = 1 << outcomeIndex;

		uint256 collateralAmountBeforeRedeem = IERC20(POINTS_ADDRESS).balanceOf(
			address(this)
		);

		IERC20(POINTS_ADDRESS).approve(
			address(REWARDER_CONTRACT),
			type(uint256).max
		);

		CONDITIONAL_TOKENS.redeemPositions(
			IERC20(POINTS_ADDRESS),
			bytes32(0),
			conditionIds[0],
			indexSets
		);

		uint256 collateralAmountAfterRedeem = IERC20(POINTS_ADDRESS).balanceOf(
			address(this)
		);

		uint256 collateralAmount = collateralAmountAfterRedeem -
			collateralAmountBeforeRedeem;

		REWARDER_CONTRACT.increaseBalancesOnSell(
			user,
			collateralAmount,
			userBalance[outcomeIndex],
			marketId,
			outcomeIndex
		);

		emit RewardsClaimed(user, marketId, outcomeIndex, collateralAmount);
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
		onlyWhitelisted
		returns (uint256 outcomeTokensBought)
	{
		_validateBuyParams(marketId, investmentAmount, outcomeIndex);

		outcomeTokensBought = _executeBuy(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);

		emit TokensBought(
			marketId,
			outcomeIndex,
			investmentAmount,
			outcomeTokensBought
		);
		return outcomeTokensBought;
	}

	function _validateBuyParams(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex
	) private view notZeroAmount(investmentAmount) {
		address market = markets[marketId].marketAddress;
		require(market != address(0), MarketDoesNotExist());
		require(
			markets[marketId].positionIds.length > outcomeIndex,
			InvalidOutcomeIndex()
		);
	}

	function _executeBuy(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) private returns (uint256 outcomeTokensBought) {
		address market = markets[marketId].marketAddress;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		outcomeTokensBought = fpmm.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		require(
			(outcomeTokensBought >= minOutcomeTokensToBuy),
			SlippageTooHigh()
		);

		markets[marketId].users.push(buyer);

		IERC20 collateralToken = fpmm.collateralToken();
		collateralToken.approve(address(REWARDER_CONTRACT), investmentAmount);

		REWARDER_CONTRACT.decreaseBalancesOnBuy(
			buyer,
			address(this),
			investmentAmount,
			outcomeTokensBought,
			marketId,
			outcomeIndex
		);

		collateralToken.approve(market, investmentAmount);
		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		CONDITIONAL_TOKENS.safeTransferFrom(
			address(this),
			address(REWARDER_CONTRACT),
			markets[marketId].positionIds[outcomeIndex],
			outcomeTokensBought,
			""
		);
	}

	/**
	 * @dev Sells outcome tokens to a market
	 * @param marketId The ID of the market
	 * @param outcomeTokensToSell Amount of outcome tokens to sell
	 * @param outcomeIndex Index of the outcome to sell
	 * @param minReturnAmount Minimum amount of collateral to receive back
	 * @param seller The address of the seller
	 * @return outcomeTokensSold Amount of outcome tokens sold
	 */
	function sellOutcomeTokens(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	)
		external
		virtual
		onlyWhenActive(marketId)
		onlyWhitelisted
		returns (uint256 outcomeTokensSold)
	{
		_validateSellParams(marketId, outcomeTokensToSell, outcomeIndex);

		uint256 returnAmount = calcReturnAmountForTokens(
			marketId,
			outcomeTokensToSell,
			outcomeIndex
		);
		require(returnAmount >= minReturnAmount, SlippageTooHigh());

		outcomeTokensSold = _executeSell(
			marketId,
			outcomeTokensToSell,
			outcomeIndex,
			returnAmount,
			seller
		);

		emit TokensSold(
			marketId,
			outcomeIndex,
			outcomeTokensSold,
			returnAmount
		);
		return outcomeTokensSold;
	}

	function _validateSellParams(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) private view notZeroAmount(outcomeTokensToSell) existingMarket(marketId) {
		require(
			markets[marketId].positionIds.length > outcomeIndex,
			InvalidOutcomeIndex()
		);
	}

	function _executeSell(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) private returns (uint256 outcomeTokensSold) {
		uint256[] memory positionIds = markets[marketId].positionIds;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(
			markets[marketId].marketAddress
		);

		uint256 routerBalanceBefore = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			outcomeTokensToSell
		);

		uint256 routerBalanceAfter = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, outcomeTokensToSell);

		uint256 routerBalanceFinal = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		outcomeTokensSold = routerBalanceAfter >= routerBalanceFinal
			? routerBalanceAfter - routerBalanceFinal
			: 0;

		if (routerBalanceFinal > routerBalanceBefore) {
			CONDITIONAL_TOKENS.safeTransferFrom(
				address(this),
				address(REWARDER_CONTRACT),
				positionIds[outcomeIndex],
				routerBalanceFinal - routerBalanceBefore,
				""
			);
		}

		IERC20(POINTS_ADDRESS).approve(
			address(REWARDER_CONTRACT),
			returnAmount
		);
		REWARDER_CONTRACT.increaseBalancesOnSell(
			seller,
			returnAmount,
			outcomeTokensSold,
			marketId,
			outcomeIndex
		);
	}

	/**
	 * @dev Creates a new prediction market
	 * @param collateralToken The address of the collateral token
	 * @param collateralAmount The amount of collateral to be added to the market
	 * @param fee The fee (in 10^18 format, where 1 = 100%)
	 * @param questionId The question ID
	 * @param outcomeSlotCount The number of outcome slots
	 * @return marketId The ID of the created market
	 */
	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32 questionId,
		uint256 outcomeSlotCount
	) public onlyWhitelisted returns (uint256 marketId) {
		require(questionId != 0, InvalidQuestionId());
		require(outcomeSlotCount > 1, InvalidOutcomeSlotCount());

		marketId = marketCount++;

		bytes32 conditionId = _prepareCondition(questionId, outcomeSlotCount);
		address marketAddress = _createMarketContract(
			collateralToken,
			conditionId,
			fee
		);

		_setupMarket(
			marketId,
			marketAddress,
			conditionId,
			outcomeSlotCount,
			collateralToken
		);

		if (collateralAmount > 0) {
			_addInitialLiquidity(
				marketId,
				collateralAmount,
				outcomeSlotCount,
				collateralToken
			);
		}

		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = conditionId;
		emit MarketCreated(marketId, marketAddress, conditionIds);
	}

	function _prepareCondition(
		bytes32 questionId,
		uint256 outcomeSlotCount
	) private returns (bytes32 conditionId) {
		CONDITIONAL_TOKENS.prepareCondition(
			address(this),
			questionId,
			outcomeSlotCount
		);
		return
			CONDITIONAL_TOKENS.getConditionId(
				address(this),
				questionId,
				outcomeSlotCount
			);
	}

	function _createMarketContract(
		address collateralToken,
		bytes32 conditionId,
		uint256 fee
	) private returns (address) {
		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = conditionId;
		return
			FACTORY.createFixedProductMarketMaker(
				address(CONDITIONAL_TOKENS),
				collateralToken,
				conditionIds,
				fee
			);
	}

	function _setupMarket(
		uint256 marketId,
		address marketAddress,
		bytes32 conditionId,
		uint256 outcomeSlotCount,
		address collateralToken
	) private {
		uint256[] memory positionIds = _calculatePositionIds(
			conditionId,
			outcomeSlotCount,
			collateralToken
		);
		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = conditionId;

		markets[marketId] = Market(
			marketAddress,
			marketId,
			positionIds,
			conditionIds,
			new address[](0),
			false,
			false
		);

		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		CONDITIONAL_TOKENS.setApprovalForAll(marketAddress, true);
	}

	function _addInitialLiquidity(
		uint256 marketId,
		uint256 collateralAmount,
		uint256 outcomeSlotCount,
		address collateralToken
	) private {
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

	function closeMarket(
		bytes32 questionId,
		uint256 outcomeIndex,
		uint256 marketId
	) public onlyWhenActive(marketId) onlyWhitelisted {
		bytes32[] memory conditionIds = markets[marketId].conditionIds;

		uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
			conditionIds[0]
		);

		// EFFECTS - Update state before external calls
		markets[marketId].isClosed = true;

		// INTERACTIONS - External calls
		uint256[] memory payouts = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[outcomeIndex] = 1;

		CONDITIONAL_TOKENS.reportPayouts(questionId, payouts);

		// Process claims for all users
		address[] memory users = markets[marketId].users;
		for (uint256 i = 0; i < users.length; i++) {
			address user = users[i];
			claimRewards(marketId, outcomeIndex, user);
		}

		emit MarketClosed(marketId, block.timestamp);
	}

	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIds
	) external returns (uint256[] memory marketsCreated) {
		marketsCreated = new uint256[](questionIds.length);
		uint256 singleMarketCollateralAmount = collateralAmount /
			questionIds.length;

		if (collateralAmount > 0) {
			IERC20(collateralToken).transferFrom(
				msg.sender,
				address(this),
				collateralAmount
			);
			IERC20(collateralToken).approve(address(this), collateralAmount);
		}

		for (uint256 i = 0; i < questionIds.length; i++) {
			marketsCreated[i] = createMarket(
				collateralToken,
				singleMarketCollateralAmount,
				fee,
				questionIds[i],
				2
			);
		}

		emit MultiBinaryMarketCreated(marketsCreated);
	}

	function closeMultiBinaryMarket(
		ClosingMarketData[] memory marketsToClose
	) external {
		for (uint256 i = 0; i < marketsToClose.length; i++) {
			closeMarket(
				marketsToClose[i].questionId,
				marketsToClose[i].outcomeIndexToPayout,
				marketsToClose[i].marketId
			);
		}
	}

	/**
	 * @dev Withdraws accumulated fees from a market
	 * @param marketId The ID of the market
	 * @return feeAmount Amount of fees withdrawn
	 */
	function withdrawMarketFees(
		uint256 marketId
	) external onlyOwner returns (uint256 feeAmount) {
		address market = markets[marketId].marketAddress;
		require(market != address(0), MarketDoesNotExist());

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		// Check withdrawable fees
		feeAmount = fpmm.feesWithdrawableBy(address(this));

		// Withdraw fees
		if (feeAmount > 0) {
			fpmm.withdrawFees(address(this));
		}

		return feeAmount;
	}

	function setRewarder(address newRewarder) external onlyOwner {
		REWARDER_CONTRACT = IRewarder(newRewarder);

		// Set approvals after address(REWARDER_CONTRACT) is configured
		CONDITIONAL_TOKENS.setApprovalForAll(newRewarder, true);
		IERC20(POINTS_ADDRESS).approve(newRewarder, type(uint256).max);
	}

	function setWhitelistContract(
		address _whitelistAddress
	) external onlyOwner {
		whitelist = IWhitelist(_whitelistAddress);
	}

	function getOutcomePrices(
		uint256 marketId
	) public view returns (uint256[] memory prices) {
		address market = markets[marketId].marketAddress;
		require(market != address(0), MarketDoesNotExist());

		uint256[] memory poolBalances = IFixedProductMarketMaker(market)
			.getPoolBalances();
		prices = new uint256[](poolBalances.length);

		uint totalLiquidity = 0;
		for (uint i = 0; i < poolBalances.length; ++i) {
			totalLiquidity += poolBalances[i];
		}

		for (uint i = 0; i < poolBalances.length; ++i) {
			prices[i] =
				((totalLiquidity - poolBalances[i]) * 1e18) /
				totalLiquidity;
		}
	}

	/**
	 * @dev Gets market information
	 * @param marketId The ID of the market
	 * @return marketAddress The address of the market
	 */
	function getMarketAddress(
		uint256 marketId
	)
		external
		view
		notZeroAddress(markets[marketId].marketAddress)
		returns (address marketAddress)
	{
		marketAddress = markets[marketId].marketAddress;

		return marketAddress;
	}

	function getPositionIds(
		uint256 marketId
	) external view returns (uint256[] memory positionIds) {
		positionIds = markets[marketId].positionIds;
	}

	function getMarketUsers(
		uint256 marketId
	) view external returns (address[] memory) {
		return markets[marketId].users;
	}

	function calculateSharesBuyAmount(
		uint256 marketId,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256 returnAmount) {
		address market = markets[marketId].marketAddress;
		require(market != address(0), MarketDoesNotExist());

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		return fpmm.calcBuyAmount(amount, outcomeIndex);
	}

	function calcReturnAmountForTokens(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) public view returns (uint256 returnAmount) {
		address market = markets[marketId].marketAddress;
		require(market != address(0), MarketDoesNotExist());

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		uint256 low = 1;
		uint256 high = outcomeTokensToSell * 2;
		uint256 bestReturn = 0;

		for (uint256 i = 0; i < 50; i++) {
			uint256 mid = (low + high) / 2;

			try fpmm.calcSellAmount(mid, outcomeIndex) returns (
				uint256 tokensRequired
			) {
				if (tokensRequired <= outcomeTokensToSell) {
					bestReturn = mid;
					low = mid + 1;
				} else {
					high = mid;
				}
			} catch {
				high = mid;
			}

			if (low >= high) break;
		}

		return bestReturn;
	}

	function _calculatePositionIds(
		bytes32 conditionId,
		uint256 outcomeSlotCount,
		address collateralToken
	) internal view returns (uint256[] memory positionIds) {
		positionIds = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			bytes32 collectionId = CONDITIONAL_TOKENS.getCollectionId(
				bytes32(0), // parent collection (empty for root)
				conditionId,
				1 << i // Binary representation of outcome
			);

			positionIds[i] = CONDITIONAL_TOKENS.getPositionId(
				IERC20(collateralToken),
				collectionId
			);
		}
		return positionIds;
	}

	function _authorizeUpgrade(
		address newImplementation
	) internal override(ERC1155ReceiverSupporter) onlyOwner {}
}
