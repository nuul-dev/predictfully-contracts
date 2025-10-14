// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface Structs {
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

	struct ClosingMarketData {
		bytes32 questionId;
		uint256 outcomeIndexToPayout;
		uint256 marketId;
	}
}
