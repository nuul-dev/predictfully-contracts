// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/interfaces/IERC20.sol";
import "./interfaces/IConditionalTokens.sol";
import "./interfaces/IFixedProductMarketMakerFactory.sol";
import "./interfaces/IFixedProductMarketMaker.sol";
import "./interfaces/IFPMMHelper.sol";
import "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin-contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin-contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts/token/ERC1155/IERC1155Receiver.sol";
/**
 * @title fpmmHelper
 * @dev A helper contract to simplify interaction with FixedProductMarketMaker
 */
contract FPMMHelper is
	IFPMMHelper,
	OwnableUpgradeable,
	UUPSUpgradeable,
	IERC1155Receiver
{
	IFixedProductMarketMakerFactory constant factory =
		IFixedProductMarketMakerFactory(
			0x79F9Dd24E67f9875810AC5058bfB029F703EbD17
		);
	IConditionalTokens constant conditionalTokens =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);

	mapping(uint256 => address) public markets;
	mapping(uint256 => uint256[]) public marketPositionIds; // Store position IDs for each market
	uint256 public marketCount;

	constructor() {
		// Constructor implementation
	}

	function initialize(address _owner) public initializer {
		__Ownable_init(_owner);
		__UUPSUpgradeable_init();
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
		return interfaceId == type(IERC1155Receiver).interfaceId;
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
	) public returns (uint256 sharesMinted) {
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

		fpmm.removeFunding(sharesToBurn);

		emit LiquidityRemoved(marketId, sharesToBurn);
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

		collateralToken.transferFrom(
			msg.sender,
			address(this),
			investmentAmount
		);

		// Approve collateral token transfer
		collateralToken.approve(market, investmentAmount);

		// Buy tokens
		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		// Get stored position ID for this market and outcome
		uint256[] memory positionIds = marketPositionIds[marketId];
		require(positionIds.length > outcomeIndex, "Invalid outcome index");

		// Transfer outcome tokens from helper to user
		conditionalTokens.safeTransferFrom(
			address(this),
			msg.sender,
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
	 * @param collateralToken The address of the collateral token
	 * @return outcomeTokensSold Amount of outcome tokens sold
	 */
	function sellOutcomeTokens(
		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell,
		address collateralToken
	) external virtual returns (uint256 outcomeTokensSold) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (returnAmount == 0) revert ZeroAmount();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		// Calculate outcome tokens to sell
		outcomeTokensSold = fpmm.calcSellAmount(returnAmount, outcomeIndex);
		if (outcomeTokensSold > maxOutcomeTokensToSell)
			revert SlippageTooHigh();

		// Get stored position ID for this market and outcome
		uint256[] memory positionIds = marketPositionIds[marketId];
		require(positionIds.length > outcomeIndex, "Invalid outcome index");

		conditionalTokens.safeTransferFrom(
			msg.sender,
			address(this),
			positionIds[outcomeIndex],
			outcomeTokensSold,
			""
		);
		// Sell tokens
		fpmm.sell(returnAmount, outcomeIndex, maxOutcomeTokensToSell);

		require(
			IERC20(collateralToken).transfer(msg.sender, returnAmount),
			"return transfer failed"
		);

		emit TokensSold(
			marketId,
			outcomeIndex,
			outcomeTokensSold,
			returnAmount
		);

		return outcomeTokensSold;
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
	) external onlyOwner returns (uint256 marketId) {
		if (collateralToken == address(0) || oracle == address(0))
			revert ZeroAddress();
		if (questionId == 0) revert InvalidQuestionId();
		if (outcomeSlotCount <= 1) revert InvalidOutcomeSlotCount();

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

		// Calculate and store position IDs for this market
		bytes32 conditionId = conditionIds[0];
		uint256[] memory positionIds = new uint256[](outcomeSlotCount);

		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			// Calculate collection ID for each outcome
			uint256[] memory partition = new uint256[](1);
			partition[0] = 1 << i; // Binary representation of outcome (1, 2, 4, 8, etc.)

			bytes32 collectionId = conditionalTokens.getCollectionId(
				bytes32(0), // parent collection (empty for root)
				conditionId,
				partition[0]
			);

			positionIds[i] = conditionalTokens.getPositionId(
				IERC20(collateralToken),
				collectionId
			);
		}

		marketPositionIds[marketId] = positionIds;
		marketCount++;

		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		conditionalTokens.setApprovalForAll(marketAddress, true);
		if (collateralAmount > 0) {
			uint256[] memory distributionHint = new uint256[](2);

			distributionHint[0] = 50;
			distributionHint[1] = 50;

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
