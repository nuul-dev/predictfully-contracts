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
import "@openzeppelin/contracts/token/ERC1155/IERC1155Receiver.sol";

import "forge-std/console.sol";

/**
 * @title FPMMRouter
 * @dev A helper contract to simplify interaction with FixedProductMarketMaker
 */

//
contract FPMMRouter is
	IFPMMRouter,
	OwnableUpgradeable,
	UUPSUpgradeable,
	IERC1155Receiver
{
	IFixedProductMarketMakerFactory constant FACTORY =
		IFixedProductMarketMakerFactory(
			0xA0bEf6Bdb7E432be208dCbc1Dc80A8734F05Ba40
		);
	IConditionalTokens constant CONDITIONAL_TOKENS =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);

	address public constant POINTS_ADDRESS =
		0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38;

	address public constant REWARDER =
		0x0A71f8667D67ca37f4617389ee407978e94971F0;

	IRewarder public constant REWARDER_CONTRACT = IRewarder(REWARDER);

	mapping(uint256 => address) public markets;
	mapping(uint256 => uint256[]) public marketPositionIds; // Store position IDs for each market
	mapping(uint256 => bytes32[]) public marketConditionIds; // Store condition IDs for each market
	uint256 public marketCount;

	address[] public whitelist;

	modifier onlyWhenActive(uint256 marketId) {
		if (isMarketClosed(marketId)) revert MarketClosed();
		_;
	}

	modifier onlyWhitelisted() {
		bool isWhitelisted = false;
		for (uint256 i = 0; i < whitelist.length; i++) {
			if (whitelist[i] == msg.sender) {
				isWhitelisted = true;

				break;
			}
		}
		if (!isWhitelisted) revert NotInWhitelist();
		_;
	}

	constructor() {
		// Constructor implementation
	}

	function initialize(address _owner) public initializer {
		__Ownable_init(_owner);
		__UUPSUpgradeable_init();

		CONDITIONAL_TOKENS.setApprovalForAll(REWARDER, true);

		whitelist.push(_owner);
	}

	function onERC1155Received(
		address /*operator*/,
		address /*from*/,
		uint256 /*id*/,
		uint256 /*value*/,
		bytes calldata /*data*/
	) public virtual override returns (bytes4) {
		return this.onERC1155Received.selector;
	}

	function onERC1155BatchReceived(
		address /*operator*/,
		address /*from*/,
		uint256[] calldata /*ids*/,
		uint256[] calldata /*values*/,
		bytes calldata /*data*/
	) public virtual override returns (bytes4) {
		return this.onERC1155BatchReceived.selector;
	}

	function supportsInterface(
		bytes4 interfaceId
	) public view virtual override returns (bool) {
		return
			interfaceId == type(IERC1155Receiver).interfaceId ||
			interfaceId == 0x01ffc9a7; // ERC165 interface ID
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
	/**
	 * @dev Claims winnings from a market
	 * @param marketId The ID of the market
	 * @param outcomeIndex Index of the outcome to claim
	 * @param collateralToken The address of the collateral token
	 * @param user The address of the user
	 */
	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address collateralToken,
		address user
	) external {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		// IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		bytes32[] memory conditionIds = marketConditionIds[marketId];
		uint256[] memory positionIds = marketPositionIds[marketId];

		if (!isMarketClosed(marketId)) revert MarketNotClosed();

		uint256[2] memory userBalance = REWARDER_CONTRACT
			.getUserMarketOutcomeTokens(user, marketId);
		if (userBalance[outcomeIndex] == 0) revert ZeroAmount();

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			userBalance[outcomeIndex]
		);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = 1 << outcomeIndex;

		uint256 collateralAmountBeforeRedeem = IERC20(collateralToken)
			.balanceOf(address(this));

		CONDITIONAL_TOKENS.redeemPositions(
			IERC20(collateralToken),
			bytes32(0),
			conditionIds[0],
			indexSets
		);

		uint256 collateralAmountAfterRedeem = IERC20(collateralToken).balanceOf(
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
		returns (uint256 outcomeTokensBought)
	{
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (investmentAmount == 0) revert ZeroAmount();
		if (isMarketClosed(marketId)) revert MarketClosed();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		// Calculate outcome tokens to buy
		outcomeTokensBought = fpmm.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		if (outcomeTokensBought < minOutcomeTokensToBuy)
			revert SlippageTooHigh();

		// Get collateral token address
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

		// Approve collateral token transfer
		collateralToken.approve(market, investmentAmount);

		// Buy tokens
		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		// Get stored position ID for this market and outcome
		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		// Transfer outcome tokens from helper to user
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

		return outcomeTokensBought;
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

		// Calculate outcome tokens to sell (for slippage check only)
		uint256 estimatedTokensToSell = fpmm.calcSellAmount(
			returnAmount,
			outcomeIndex
		);

		if (estimatedTokensToSell > maxOutcomeTokensToSell)
			revert SlippageTooHigh();

		// Get stored position ID for this market and outcome
		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		uint256 routerBalanceBefore = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		// Transfer maximum amount of tokens to router
		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			estimatedTokensToSell
		);

		uint256 routerBalanceAfter = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		// Sell tokens - this will determine actual amount sold
		fpmm.sell(returnAmount, outcomeIndex, maxOutcomeTokensToSell);

		// Calculate actual tokens sold
		uint256 routerBalanceFinal = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		// Ensure we don't have underflow
		if (routerBalanceAfter >= routerBalanceFinal) {
			outcomeTokensSold = routerBalanceAfter - routerBalanceFinal;
		} else {
			// This shouldn't happen, but handle it gracefully
			outcomeTokensSold = 0;
		}

		// If we transferred more than needed, return excess to rewarder
		if (routerBalanceFinal > routerBalanceBefore) {
			uint256 excessTokens = routerBalanceFinal - routerBalanceBefore;
			CONDITIONAL_TOKENS.safeTransferFrom(
				address(this),
				address(REWARDER_CONTRACT),
				positionIds[outcomeIndex],
				excessTokens,
				""
			);
		}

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

	function addToWhitelist(address adminAddress) external onlyOwner {
		whitelist.push(adminAddress);
	}

	function removeFromWhitelist(address user) external onlyOwner {
		if (user == address(0)) revert ZeroAddress();

		for (uint256 i = 0; i < whitelist.length; i++) {
			if (whitelist[i] == user) {
				whitelist[i] = whitelist[whitelist.length - 1];

				whitelist.pop();

				return;
			}
		}
		revert AddressToRemoveNotFound();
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

		bool isClosed = true;

		for (uint256 i = 0; i < conditionIds.length; i++) {
			// First check if the condition exists
			uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
				conditionIds[i]
			);
			if (outcomeSlotCount == 0) {
				// Condition doesn't exist
				isClosed = false;
				break;
			}

			// Check if condition is resolved by checking payoutDenominator
			// According to the ConditionalTokens contract, payoutDenominator > 0 means resolved
			try CONDITIONAL_TOKENS.payoutDenominator(conditionIds[i]) returns (
				uint256 denominator
			) {
				if (denominator == 0) {
					// Condition exists but is not resolved yet
					isClosed = false;
					break;
				}
			} catch {
				// If the call fails, assume condition is not resolved
				isClosed = false;
				break;
			}
		}

		return isClosed;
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

		CONDITIONAL_TOKENS.prepareCondition(
			oracle,
			questionId,
			outcomeSlotCount
		);

		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = CONDITIONAL_TOKENS.getConditionId(
			oracle,
			questionId,
			outcomeSlotCount
		);

		address marketAddress = FACTORY.createFixedProductMarketMaker(
			address(CONDITIONAL_TOKENS),
			collateralToken,
			conditionIds,
			fee
		);

		marketId = marketCount;
		markets[marketId] = marketAddress;

		// Calculate and store position IDs for this market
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

		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		CONDITIONAL_TOKENS.setApprovalForAll(marketAddress, true);
		if (collateralAmount > 0) {
			uint256[] memory distributionHint = new uint256[](outcomeSlotCount);

			// Equal distribution across all outcomes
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

		// Check withdrawable fees
		feeAmount = fpmm.feesWithdrawableBy(address(this));

		// Withdraw fees
		if (feeAmount > 0) {
			fpmm.withdrawFees(address(this));
		}

		return feeAmount;
	}

	function _authorizeUpgrade(
		address newImplementation
	) internal override onlyOwner {}
}
