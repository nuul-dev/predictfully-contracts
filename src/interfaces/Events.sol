// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface Events {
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

	event MultiBinaryMarketCreated(uint256[] marketIds);
}
