// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {Base} from "src/Base.sol";

contract IsTokenExistTest is VaultSetUp {
	function test_isTokenExist() public {
		assertFalse(vaultHarness.isTokenExists(UNISWAP_TOKEN_ADDRESS));

		vm.prank(admin);
		vaultHarness.addNewToken(UNISWAP_TOKEN_ADDRESS);

		assertTrue(vaultHarness.isTokenExists(UNISWAP_TOKEN_ADDRESS));
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vaultHarness.isTokenExists(address(0));
	}
}
