// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMakerFactory} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";

struct Market {
	address marketAddress;
	uint256 marketID;
	bytes32 questionID;
	uint256[] positionIDs;
	bytes32[] conditionIDs;
	address[] users;
	address collateralToken;
	bool isClosed;
	bool isPaused;
}

struct ClosingMarketData {
	uint256 outcomeIndexToPayout;
	uint256 marketID;
}

library MarketsStorage {
	struct Storage {
		mapping(uint256 => Market) markets;
		uint256 marketCount;
	}

	bytes32 constant MARKETS_STORAGE_POSITION = keccak256("markets-storage");

	function getMarketsStorage() internal pure returns (Storage storage s) {
		bytes32 position = MARKETS_STORAGE_POSITION;
		assembly {
			s.slot := position
		}
	}
}
