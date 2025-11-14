// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultEvents} from "src/interfaces/Vault/IVaultEvents.sol";
import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {Base} from "src/Base.sol";

contract AddNewTokenTest is VaultSetUp {
	function test_addNewToken() public {
		vm.expectEmit(true, true, true, true);
		emit IVaultEvents.NewTokenAdded(admin, UNISWAP_TOKEN_ADDRESS);

		vm.prank(admin);
		vault.addNewToken(UNISWAP_TOKEN_ADDRESS);
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.prank(admin);
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.addNewToken(address(0));
	}

	function test_RevertIf_tokenAlreadyExists() public {
		vm.prank(admin);
		vm.expectRevert(IVaultErrors.TokenAlreadyExists.selector);
		vault.addNewToken(WAVAX_ADDRESS);
	}

	function test_RevertIf_notWhitelisted() public {
		vm.prank(user1);
		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vault.addNewToken(UNISWAP_TOKEN_ADDRESS);
	}
}
