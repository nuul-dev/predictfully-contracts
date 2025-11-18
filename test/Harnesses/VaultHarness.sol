// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Vault} from "src/Vault.sol";
import {VaultStorage} from "src/libraries/storages/VaultStorage.sol";

contract VaultHarness is Vault {
	address[] public userArray;

	constructor() {}

	function initializeForTest(address initialOwner, address _addressesProvider) public {
		super.initialize(initialOwner, _addressesProvider);
	}

	function isTokenExists(address token) public view returns (bool success) {
		success = _isTokenExists(token);
	}
}
