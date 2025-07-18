// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IFPMMRouter {
	struct MarketPrices {
		uint256 marketId;
		uint256[] prices;
	}

	struct Market {
		address marketAddress;
		uint256 marketId;
		uint256[] positionIds;
		bytes32[] conditionIds;
		address[] users;
		bool isClosed;
		bool isPaused;
	}

	event MarketCreated(
		uint256 indexed marketId,
		address market,
		bytes32[] conditionIds
	);
	event LiquidityAdded(
		uint256 indexed marketId,
		uint256 amount,
		uint256 sharesMinted
	);
	event LiquidityRemoved(uint256 indexed marketId, uint256 sharesRemoved);
	event TokensBought(
		uint256 indexed marketId,
		uint256 outcomeIndex,
		uint256 investment,
		uint256 tokensBought
	);
	event TokensSold(
		uint256 indexed marketId,
		uint256 outcomeIndex,
		uint256 tokensSold,
		uint256 returnAmount
	);

	event RewardsClaimed(
		address indexed user,
		uint256 indexed marketId,
		uint256 indexed outcomeIndex,
		uint256 collateralAmount
	);

	event MarketClosed(uint256 indexed marketId, uint256 timestamp);

	error ZeroAddress();
	error ZeroAmount();
	error SlippageTooHigh();
	error MarketDoesNotExist();
	error InvalidQuestionId();
	error InvalidOutcomeSlotCount();
	error InvalidOutcomeIndex();
	error InvalidDistributionHintSum();
	error InvalidDistributionHintLength();
	error ConditionNotResolved();
	error MarketAlreadyClosed();
	error MarketNotClosed();
	error NotInWhitelist();
	error AddressToRemoveNotFound();

	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external returns (uint256 sharesMinted);

	function addToWhitelist(address user) external;

	function removeFromWhitelist(address user) external;

	function removeLiquidity(uint256 marketId, uint256 sharesToBurn) external;

	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address user
	) external;

	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) external returns (uint256 outcomeTokensBought);

	function sellOutcomeTokens(
		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell,
		address seller
	) external returns (uint256 outcomeTokensSold);

	function getOutcomePrices(
		uint256 marketId
	) external view returns (uint256[] memory);

	function getOutcomePrices(
		uint256[] memory marketIds
	) external view returns (MarketPrices[] memory marketPrices);

	function getMarketAddress(
		uint256 marketId
	) external view returns (address marketAddress);

	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32 questionId,
		uint256 outcomeSlotCount
	) external returns (uint256 marketId);

	function closeMarket(
		bytes32 questionId,
		uint256 outcomeIndex,
		uint256 marketId
	) external;

	function withdrawMarketFees(
		uint256 marketId
	) external returns (uint256 feeAmount);

	function calculateSharesBuyAmount(
		uint256 marketId,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256);

	function calculatePointsSellAmount(
		uint256 marketId,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256);

	function setRewarder(address newRewarder) external;
}
