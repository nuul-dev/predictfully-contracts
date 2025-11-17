// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IRouterEvents {
	event MarketCreated(
		uint256[] marketIDs,
		address[] marketAddress,
		string marketType,
		uint256 optionsCount,
		bytes data
	);

	event LiquidityAdded(uint256 indexed marketID, uint256 amount, uint256 sharesMinted);

	event LiquidityRemoved(uint256 indexed marketID, uint256 sharesRemoved);

	event TokensBought(
		address buyer,
		uint256 indexed marketID,
		uint256 optionID,
		uint256 investment,
		uint256 tokensBought
	);

	event TokensSold(
		address seller,
		uint256 indexed marketID,
		uint256 optionID,
		uint256 tokensSold,
		uint256 returnAmount
	);

	event RewardsClaimed(
		address indexed user,
		uint256 indexed marketID,
		uint256 indexed optionID,
		uint256 collateralAmount
	);

	event MultiBinaryMarketCreated(uint256[] marketIDs);
	event MarketClosed(uint256 indexed marketID, uint256 outcomeIndexOfWinner);
	event MarketCancelled(uint256 indexed marketID);

	event RouterInitialized(address indexed owner, address indexed addressesProvider);
}
