// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IFPMMHelper {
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

	error ZeroAddress();
	error ZeroAmount();
	error SlippageTooHigh();
	error MarketDoesNotExist();
	error InvalidQuestionId();
	error InvalidOutcomeSlotCount();
	error InvalidDistributionHintSum();
	error InvalidDistributionHintLength();

	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external returns (uint256 sharesMinted);

	function removeLiquidity(uint256 marketId, uint256 sharesToBurn) external;

	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy
	) external returns (uint256 outcomeTokensBought);

	function sellOutcomeTokens(
		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell,
		address collateralToken
	) external returns (uint256 outcomeTokensSold);

	// function calcBuyOutcomeTokens(
	// 	uint256 marketId,
	// 	uint256 investmentAmount,
	// 	uint256 outcomeIndex,
	// 	uint256 maxOutcomeTokensToBuy,
	// 	address collateralToken
	// ) external view returns (uint256 outcomeTokensToBuy);
}
