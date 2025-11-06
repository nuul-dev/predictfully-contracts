// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IConditionalTokens} from "./interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMakerFactory} from "./interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IFixedProductMarketMaker} from "./interfaces/external/IFixedProductMarketMaker.sol";
import {IFPMMRouterV2} from "./interfaces/IFPMMRouterV2.sol";
import {IVault} from "./interfaces/external/IVault.sol";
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

	IVault public VAULT_CONTRACT;

	mapping(uint256 => Market) public markets;
	uint256 public marketCount;

	modifier onlyWhenActive(uint256 marketID) {
		require(!markets[marketID].isClosed, MarketAlreadyClosed());
		_;
	}

	modifier onlyWhenClosed(uint256 marketID) {
		require(markets[marketID].isClosed, MarketNotClosed());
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

	modifier existingMarket(uint256 marketID) {
		require(
			markets[marketID].marketAddress != address(0),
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
		address _vaultAddress
	) public initializer {
		super.initialize(_owner);
		whitelist = IWhitelist(_whitelistAddress);
		VAULT_CONTRACT = IVault(_vaultAddress);
	}

	/**
	 * @dev Adds liquidity to a market
	 * @param marketID The ID of the market
	 * @param fundingAmount Amount of collateral tokens to add
	 * @param distributionHint Initial distribution hint (only needed for first funding)
	 * @param collateralToken The address of the collateral token
	 * @return sharesMinted Amount of shares minted
	 */
	function addLiquidity(
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] memory distributionHint,
		address collateralToken
	)
		public
		onlyWhenActive(marketID)
		notZeroAmount(fundingAmount)
		returns (uint256 sharesMinted)
	{
		require(distributionHint.length <= 2, InvalidDistributionHintLength());

		address market = markets[marketID].marketAddress;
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

		emit LiquidityAdded(marketID, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	/**
	 * @dev Removes liquidity from a market
	 * @param marketID The ID of the market
	 * @param sharesToBurn Amount of pool shares to burn
	 */
	function removeLiquidity(
		uint256 marketID,
		uint256 sharesToBurn
	) external notZeroAmount(sharesToBurn) {
		address market = markets[marketID].marketAddress;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		address collateralToken = markets[marketID].collateralToken;

		require(
			fpmm.balanceOf(msg.sender) >= sharesToBurn,
			InsufficientBalance()
		);

		fpmm.transferFrom(msg.sender, address(this), sharesToBurn);

		uint256 collateralBefore = IERC20(collateralToken).balanceOf(
			address(this)
		);

		fpmm.removeFundingToCollateral(sharesToBurn);

		uint256 collateralAfter = IERC20(collateralToken).balanceOf(
			address(this)
		);
		uint256 collateralReceived = collateralAfter - collateralBefore;

		require(
			IERC20(collateralToken).transfer(msg.sender, collateralReceived),
			TransferFailed()
		);

		emit LiquidityRemoved(marketID, sharesToBurn);
	}

	/**
	 * @dev Claims winnings from a market
	 * @param marketID The ID of the market
	 * @param outcomeIndex Index of the outcome to claim
	 * @param user The address of the user
	 */
	function claimRewards(
		uint256 marketID,
		uint256 outcomeIndex,
		address user
	)
		public
		onlyWhenClosed(marketID)
		notZeroAddress(markets[marketID].marketAddress)
	{
		bytes32[] memory conditionIDs = markets[marketID].conditionIDs;
		uint256[] memory positionIDs = markets[marketID].positionIDs;
		address collateralToken = markets[marketID].collateralToken;

		uint256[10] memory userBalance = VAULT_CONTRACT
			.getUserMarketOutcomeTokens(user, marketID);
		if (userBalance[outcomeIndex] == 0) return;

		VAULT_CONTRACT.transferOutcomeTokens(
			address(this),
			positionIDs[outcomeIndex],
			userBalance[outcomeIndex]
		);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = 1 << outcomeIndex;

		uint256 collateralAmountBeforeRedeem = IERC20(collateralToken)
			.balanceOf(address(this));

		IERC20(collateralToken).approve(
			address(VAULT_CONTRACT),
			type(uint256).max
		);

		CONDITIONAL_TOKENS.redeemPositions(
			IERC20(collateralToken),
			bytes32(0),
			conditionIDs[0],
			indexSets
		);

		uint256 collateralAmountAfterRedeem = IERC20(collateralToken).balanceOf(
			address(this)
		);

		uint256 collateralAmount = collateralAmountAfterRedeem -
			collateralAmountBeforeRedeem;

		VAULT_CONTRACT.increaseBalancesOnSell(
			user,
			markets[marketID].collateralToken,
			collateralAmount,
			userBalance[outcomeIndex],
			marketID,
			outcomeIndex
		);

		emit RewardsClaimed(user, marketID, outcomeIndex, collateralAmount);
	}

	/**
	 * @dev Buys outcome tokens from a market
	 * @param marketID The ID of the market
	 * @param investmentAmount Amount of collateral to invest
	 * @param outcomeIndex Index of the outcome to buy
	 * @param minOutcomeTokensToBuy Minimum acceptable amount of outcome tokens
	 * @param buyer The address of the buyer
	 * @return outcomeTokensBought Amount of outcome tokens bought
	 */
	function buyOutcomeTokens(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	)
		external
		virtual
		onlyWhenActive(marketID)
		onlyWhitelisted
		returns (uint256 outcomeTokensBought)
	{
		_validateBuyParams(marketID, investmentAmount, outcomeIndex);

		outcomeTokensBought = _executeBuy(
			marketID,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);

		emit TokensBought(
			buyer,
			marketID,
			outcomeIndex,
			investmentAmount,
			outcomeTokensBought
		);
		return outcomeTokensBought;
	}

	function _validateBuyParams(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex
	) private view notZeroAmount(investmentAmount) {
		address market = markets[marketID].marketAddress;
		require(market != address(0), MarketDoesNotExist());
		require(
			markets[marketID].positionIDs.length > outcomeIndex,
			InvalidOutcomeIndex()
		);
	}

	function _executeBuy(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) private returns (uint256 outcomeTokensBought) {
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

		CONDITIONAL_TOKENS.safeTransferFrom(
			address(this),
			address(VAULT_CONTRACT),
			markets[marketID].positionIDs[outcomeIndex],
			outcomeTokensBought,
			""
		);
	}

	/**
	 * @dev Sells outcome tokens to a market
	 * @param marketID The ID of the market
	 * @param outcomeTokensToSell Amount of outcome tokens to sell
	 * @param outcomeIndex Index of the outcome to sell
	 * @param minReturnAmount Minimum amount of collateral to receive back
	 * @param seller The address of the seller
	 * @return outcomeTokensSold Amount of outcome tokens sold
	 */
	function sellOutcomeTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	)
		external
		virtual
		onlyWhenActive(marketID)
		onlyWhitelisted
		returns (uint256 outcomeTokensSold)
	{
		_validateSellParams(marketID, outcomeTokensToSell, outcomeIndex);

		uint256 returnAmount = calcReturnAmountForTokens(
			marketID,
			outcomeTokensToSell,
			outcomeIndex
		);
		require(returnAmount >= minReturnAmount, SlippageTooHigh());

		outcomeTokensSold = _executeSell(
			marketID,
			outcomeTokensToSell,
			outcomeIndex,
			returnAmount,
			seller
		);

		emit TokensSold(
			seller,
			marketID,
			outcomeIndex,
			outcomeTokensSold,
			returnAmount
		);
		return outcomeTokensSold;
	}

	function _validateSellParams(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) private view notZeroAmount(outcomeTokensToSell) existingMarket(marketID) {
		require(
			markets[marketID].positionIDs.length > outcomeIndex,
			InvalidOutcomeIndex()
		);
	}

	function _executeSell(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 returnAmount,
		address seller
	) private returns (uint256 outcomeTokensSold) {
		uint256[] memory positionIDs = markets[marketID].positionIDs;
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(
			markets[marketID].marketAddress
		);
		address collateralToken = markets[marketID].collateralToken;

		uint256 routerBalanceBefore = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		VAULT_CONTRACT.transferOutcomeTokens(
			address(this),
			positionIDs[outcomeIndex],
			outcomeTokensToSell
		);

		uint256 routerBalanceAfter = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, outcomeTokensToSell);

		uint256 routerBalanceFinal = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIDs[outcomeIndex]
		);

		outcomeTokensSold = routerBalanceAfter >= routerBalanceFinal
			? routerBalanceAfter - routerBalanceFinal
			: 0;

		if (routerBalanceFinal > routerBalanceBefore) {
			CONDITIONAL_TOKENS.safeTransferFrom(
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

	/**
	 * @dev Creates a new prediction market
	 * @param collateralToken The address of the collateral token
	 * @param collateralAmount The amount of collateral to be added to the market
	 * @param fee The fee (in 10^18 format, where 1 = 100%)
	 * @param questionID The question ID
	 * @param outcomeSlotCount The number of outcome slots
	 * @return marketID The ID of the created market
	 */
	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32 questionID,
		uint256 outcomeSlotCount
	) public onlyWhitelisted returns (uint256 marketID) {
		require(questionID != 0, InvalidQuestionID());
		require(outcomeSlotCount > 1, InvalidOutcomeSlotCount());

		marketID = marketCount++;

		bytes32 conditionID = _prepareCondition(questionID, outcomeSlotCount);
		address marketAddress = _createMarketContract(
			collateralToken,
			conditionID,
			fee
		);

		_setupMarket(
			marketID,
			marketAddress,
			conditionID,
			outcomeSlotCount,
			collateralToken
		);

		if (collateralAmount > 0) {
			_addInitialLiquidity(
				marketID,
				collateralAmount,
				outcomeSlotCount,
				collateralToken
			);
		}

		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;
		emit MarketCreated(marketID, marketAddress, conditionIDs);
	}

	function _prepareCondition(
		bytes32 questionID,
		uint256 outcomeSlotCount
	) private returns (bytes32 conditionID) {
		CONDITIONAL_TOKENS.prepareCondition(
			address(this),
			questionID,
			outcomeSlotCount
		);
		return
			CONDITIONAL_TOKENS.getConditionId(
				address(this),
				questionID,
				outcomeSlotCount
			);
	}

	function _createMarketContract(
		address collateralToken,
		bytes32 conditionID,
		uint256 fee
	) private returns (address) {
		bytes32[] memory conditionIDs = new bytes32[](1);
		conditionIDs[0] = conditionID;
		return
			FACTORY.createFixedProductMarketMaker(
				address(CONDITIONAL_TOKENS),
				collateralToken,
				conditionIDs,
				fee
			);
	}

	function _setupMarket(
		uint256 marketID,
		address marketAddress,
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) private {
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
			positionIDs,
			conditionIDs,
			new address[](0),
			collateralToken,
			false,
			false
		);

		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		CONDITIONAL_TOKENS.setApprovalForAll(marketAddress, true);
	}

	function _addInitialLiquidity(
		uint256 marketID,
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
			marketID,
			collateralAmount,
			distributionHint,
			collateralToken
		);
	}

	function closeMarket(
		bytes32 questionID,
		uint256 outcomeIndex,
		uint256 marketID
	) public onlyWhenActive(marketID) onlyWhitelisted {
		bytes32[] memory conditionIDs = markets[marketID].conditionIDs;

		uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
			conditionIDs[0]
		);

		// EFFECTS - Update state before external calls
		markets[marketID].isClosed = true;

		// INTERACTIONS - External calls
		uint256[] memory payouts = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[outcomeIndex] = 1;

		CONDITIONAL_TOKENS.reportPayouts(questionID, payouts);

		// Process claims for all users
		address[] memory users = markets[marketID].users;
		for (uint256 i = 0; i < users.length; i++) {
			address user = users[i];
			claimRewards(marketID, outcomeIndex, user);
		}

		emit MarketClosed(marketID, block.timestamp);
	}

	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIDs
	) external returns (uint256[] memory marketsCreated) {
		marketsCreated = new uint256[](questionIDs.length);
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
			marketsCreated[i] = createMarket(
				collateralToken,
				singleMarketCollateralAmount,
				fee,
				questionIDs[i],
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
				marketsToClose[i].questionID,
				marketsToClose[i].outcomeIndexToPayout,
				marketsToClose[i].marketID
			);
		}
	}

	/**
	 * @dev Withdraws accumulated fees from a market
	 * @param marketID The ID of the market
	 * @return feeAmount Amount of fees withdrawn
	 */
	function withdrawMarketFees(
		uint256 marketID
	) external onlyOwner returns (uint256 feeAmount) {
		address market = markets[marketID].marketAddress;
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

	function setVault(address newVault) external onlyOwner {
		VAULT_CONTRACT = IVault(newVault);

		// Set approvals after address(VAULT_CONTRACT) is configured
		CONDITIONAL_TOKENS.setApprovalForAll(newVault, true);
		IERC20(POINTS_ADDRESS).approve(newVault, type(uint256).max);
	}

	function setWhitelistContract(
		address _whitelistAddress
	) external onlyOwner {
		whitelist = IWhitelist(_whitelistAddress);
	}

	function getOutcomePrices(
		uint256 marketID
	) public view returns (uint256[] memory prices) {
		address market = markets[marketID].marketAddress;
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
	 * @param marketID The ID of the market
	 * @return marketAddress The address of the market
	 */
	function getMarketAddress(
		uint256 marketID
	)
		external
		view
		notZeroAddress(markets[marketID].marketAddress)
		returns (address marketAddress)
	{
		marketAddress = markets[marketID].marketAddress;

		return marketAddress;
	}

	function getPositionIDs(
		uint256 marketID
	) external view returns (uint256[] memory positionIDs) {
		positionIDs = markets[marketID].positionIDs;
	}

	function getMarketUsers(
		uint256 marketID
	) external view returns (address[] memory) {
		return markets[marketID].users;
	}

	// TODO: require on zero amount??
	function calculateSharesBuyAmount(
		uint256 marketID,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256 returnAmount) {
		address market = markets[marketID].marketAddress;
		require(market != address(0), MarketDoesNotExist());

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		return fpmm.calcBuyAmount(amount, outcomeIndex);
	}

	// TODO: require  outcomeTokensToSell
	function calcReturnAmountForTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) public view returns (uint256 returnAmount) {
		address market = markets[marketID].marketAddress;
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

	function _calculatePositionIDs(
		bytes32 conditionID,
		uint256 outcomeSlotCount,
		address collateralToken
	) internal view returns (uint256[] memory positionIDs) {
		positionIDs = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			bytes32 collectionID = CONDITIONAL_TOKENS.getCollectionId(
				bytes32(0), // parent collection (empty for root)
				conditionID,
				1 << i // Binary representation of outcome
			);

			positionIDs[i] = CONDITIONAL_TOKENS.getPositionId(
				IERC20(collateralToken),
				collectionID
			);
		}
		return positionIDs;
	}

	function _authorizeUpgrade(
		address newImplementation
	) internal override(ERC1155ReceiverSupporter) onlyOwner {}
}
