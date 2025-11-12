// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMakerFactory} from "./interfaces/external/IFixedProductMarketMakerFactory.sol";

library BaseStorage {
	struct Storage {
		address addressesProvider;
	}

	bytes32 private constant BASE_STORAGE_LOCATION = 0x64b5b0d0a4a8af18e7f085c8ab876e567869a4381b04891c2b0379a546db438f;

	function getBaseStorage() internal pure returns (Storage storage $) {
		assembly {
			$.slot := BASE_STORAGE_LOCATION
		}
	}
}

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

	function _getAddressesProvider() internal view returns (IAddressesProvider) {
		return IAddressesProvider(BaseStorage.getBaseStorage().addressesProvider);
	}

	function _setAddressesProvider(address _addressesProvider) internal {
		if (_addressesProvider == address(0)) revert ZeroAddress();
		BaseStorage.getBaseStorage().addressesProvider = _addressesProvider;
	}

	constructor() {
		_disableInitializers();
	}
}
