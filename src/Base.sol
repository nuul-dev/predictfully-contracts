// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMakerFactory} from "./interfaces/external/IFixedProductMarketMakerFactory.sol";

abstract contract Base {
	error ZeroAddress();
	error ZeroAmount();
	error NotWhitelisted();
	error InsufficientBalance();
	error TransferFailed();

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

	constructor() {
		_disableInitializers();
	}
}
