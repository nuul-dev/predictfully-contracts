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

	address public REWARDER;

	IRewarder public REWARDER_CONTRACT;

	mapping(uint256 => address) public markets;
	mapping(uint256 => uint256[]) public marketPositionIds; // Store position IDs for each market
	mapping(uint256 => bytes32[]) public marketConditionIds; // Store condition IDs for each market
	mapping(uint256 => Market) public marketStructs;
	uint256 public marketCount;

	address[] public whitelist;

	modifier onlyWhenActive(uint256 marketId) {
		if (isMarketClosed(marketId)) revert MarketAlreadyClosed();
		_;
	}

	modifier onlyWhenClosed(uint256 marketId) {
		if (!isMarketClosed(marketId)) revert MarketNotClosed();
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

		whitelist.push(_owner);
	}

	function initialize5() public reinitializer(5) {
		REWARDER = 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716;
		REWARDER_CONTRACT = IRewarder(REWARDER);

		// Set approvals after REWARDER is configured
		CONDITIONAL_TOKENS.setApprovalForAll(REWARDER, true);
		IERC20(POINTS_ADDRESS).approve(REWARDER, type(uint256).max);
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
	 * @param user The address of the user
	 */
	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address user
	) public onlyWhenClosed(marketId) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		// IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		bytes32[] memory conditionIds = marketConditionIds[marketId];
		uint256[] memory positionIds = marketPositionIds[marketId];

		if (!isMarketClosed(marketId)) revert MarketNotClosed();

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

		IERC20(POINTS_ADDRESS).approve(REWARDER, type(uint256).max);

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
		returns (uint256 outcomeTokensBought)
	{
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (investmentAmount == 0) revert ZeroAmount();
		if (isMarketClosed(marketId)) revert MarketAlreadyClosed();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		outcomeTokensBought = fpmm.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		if (outcomeTokensBought < minOutcomeTokensToBuy)
			revert SlippageTooHigh();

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

		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		CONDITIONAL_TOKENS.safeTransferFrom(
			address(this),
			REWARDER,
			positionIds[outcomeIndex],
			outcomeTokensBought,
			""
		);

		marketStructs[marketId].users.push(buyer);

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
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (outcomeTokensToSell == 0) revert ZeroAmount();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		uint256 returnAmount = calcReturnAmountForTokens(
			marketId,
			outcomeTokensToSell,
			outcomeIndex
		);

		if (returnAmount < minReturnAmount) revert SlippageTooHigh();

		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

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

		uint256 actualTokensToSell = routerBalanceAfter;

		if (returnAmount < minReturnAmount) revert SlippageTooHigh();

		fpmm.sell(returnAmount, outcomeIndex, actualTokensToSell);

		uint256 routerBalanceFinal = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		outcomeTokensSold = routerBalanceAfter - routerBalanceFinal;

		if (routerBalanceAfter >= routerBalanceFinal) {
			outcomeTokensSold = routerBalanceAfter - routerBalanceFinal;
		} else {
			outcomeTokensSold = 0;
		}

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
	) external onlyWhitelisted returns (uint256 marketId) {
		if (questionId == 0) revert InvalidQuestionId();
		if (outcomeSlotCount <= 1) revert InvalidOutcomeSlotCount();

		// Prepare condition first
		CONDITIONAL_TOKENS.prepareCondition(
			address(this),
			questionId,
			outcomeSlotCount
		);

		// Get condition ID
		bytes32 conditionId = CONDITIONAL_TOKENS.getConditionId(
			address(this),
			questionId,
			outcomeSlotCount
		);

		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = conditionId;

		// Create the market through factory
		address marketAddress = FACTORY.createFixedProductMarketMaker(
			address(CONDITIONAL_TOKENS),
			collateralToken,
			conditionIds,
			fee
		);

		// Assign market ID and store market address
		marketId = marketCount;
		markets[marketId] = marketAddress;

		// Calculate position IDs after market creation
		uint256[] memory positionIds = new uint256[](outcomeSlotCount);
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

		// Store position IDs and condition IDs
		marketPositionIds[marketId] = positionIds;
		marketConditionIds[marketId] = conditionIds;

		// Create market struct
		marketStructs[marketId] = Market(
			marketAddress,
			marketId,
			positionIds,
			conditionIds,
			new address[](0),
			false,
			false
		);

		// Increment market count
		marketCount++;

		// Set approvals for the market
		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		CONDITIONAL_TOKENS.setApprovalForAll(marketAddress, true);

		// Add initial liquidity if specified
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

	function closeMarket(
		bytes32 questionId,
		uint256 outcomeIndex,
		uint256 marketId
	) external onlyWhitelisted {
		if (isMarketClosed(marketId)) revert MarketAlreadyClosed();

		bytes32[] memory conditionIds = marketConditionIds[marketId];

		uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
			conditionIds[0]
		);

		uint256[] memory payouts = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[outcomeIndex] = 1;

		CONDITIONAL_TOKENS.reportPayouts(questionId, payouts);

		marketStructs[marketId].isClosed = true;

		for (uint256 i = 0; i < marketStructs[marketId].users.length; i++) {
			address user = marketStructs[marketId].users[i];
			claimRewards(marketId, outcomeIndex, user);
		}

		emit MarketClosed(marketId, block.timestamp);
	}

	function setRewarder(address newRewarder) external onlyOwner {
		REWARDER = newRewarder;
		REWARDER_CONTRACT = IRewarder(newRewarder);

		// Set approvals after REWARDER is configured
		CONDITIONAL_TOKENS.setApprovalForAll(newRewarder, true);
		IERC20(POINTS_ADDRESS).approve(newRewarder, type(uint256).max);
		REWARDER_CONTRACT.setRouterAddress(REWARDER);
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
			uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
				conditionIds[i]
			);
			if (outcomeSlotCount == 0) {
				isClosed = false;
				break;
			}

			try CONDITIONAL_TOKENS.payoutDenominator(conditionIds[i]) returns (
				uint256 denominator
			) {
				if (denominator == 0) {
					isClosed = false;
					break;
				}
			} catch {
				isClosed = false;
				break;
			}
		}

		return isClosed;
	}

	function calculateSharesBuyAmount(
		uint256 marketId,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256 returnAmount) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		return fpmm.calcBuyAmount(amount, outcomeIndex);
	}

	function calcReturnAmountForTokens(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) public view returns (uint256 returnAmount) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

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

	function _authorizeUpgrade(
		address newImplementation
	) internal override onlyOwner {}
}
