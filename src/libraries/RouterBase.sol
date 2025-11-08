// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

import {IWhitelist} from "lib/helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "../interfaces/external/IVault.sol";
import {
	IConditionalTokens
} from "../interfaces/external/IConditionalTokens.sol";
import {
	IFixedProductMarketMakerFactory
} from "../interfaces/external/IFixedProductMarketMakerFactory.sol";
import {Structs} from "../interfaces/Structs.sol";
import {Errors} from "../interfaces/Errors.sol";

/**
 * @title RouterBase
 * @notice Central storage and modifiers for FPMMRouterV2
 */
abstract contract RouterBase is Structs, Errors {
	struct Storage {
		mapping(uint256 => Market) markets;
		uint256 marketCount;
		IWhitelist whitelist;
		IVault vault;
		IConditionalTokens conditionalTokens;
		IFixedProductMarketMakerFactory factory;
		address pointsAddress;
	}

	Storage internal s;

	modifier onlyWhenActive(uint256 marketID) {
		if (s.markets[marketID].isClosed) revert MarketAlreadyClosed();
		_;
	}

	modifier onlyWhenClosed(uint256 marketID) {
		if (!s.markets[marketID].isClosed) revert MarketNotClosed();
		_;
	}

	modifier onlyWhitelisted() {
		if (!s.whitelist.isWhitelisted(msg.sender)) revert NotWhitelisted();
		_;
	}

	modifier notZeroAddress(address _address) {
		if (_address == address(0)) revert ZeroAddress();
		_;
	}

	modifier notZeroAmount(uint256 amount) {
		if (amount == 0) revert ZeroAmount();
		_;
	}

	modifier existingMarket(uint256 marketID) {
		if (s.markets[marketID].marketAddress == address(0))
			revert MarketDoesNotExist();
		_;
	}
}
