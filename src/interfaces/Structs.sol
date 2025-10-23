// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

interface Structs {
	struct MarketPrices {
		uint256 marketID;
		uint256[] prices;
	}
	struct Market {
		address marketAddress;
		uint256 marketID;
		uint256[] positionIDs;
		bytes32[] conditionIDs;
		address[] users;
		address collateralToken;
		bool isClosed;
		bool isPaused;
	}

	struct ClosingMarketData {
		bytes32 questionID;
		uint256 outcomeIndexToPayout;
		uint256 marketID;
	}
}
