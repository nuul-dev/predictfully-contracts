// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {Base} from "src/Base.sol";

contract RemoveTokenFromListTest is VaultSetUp {
	function test_removeTokenFromList() public {
		address[] memory tokenAddressesBefore = vaultHarness.getAllTokenAddresses();
		uint256 lengthBefore = tokenAddressesBefore.length;

		vm.prank(admin);
		vaultHarness.removeTokenFromList(WAVAX_ADDRESS);

		address[] memory tokenAddressesAfter = vaultHarness.getAllTokenAddresses();
		uint256 lengthAfter = tokenAddressesAfter.length;

		assertEq(lengthBefore - 1, lengthAfter);
		assertFalse(vaultHarness.isTokenExists(WAVAX_ADDRESS));
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.prank(admin);
		vm.expectRevert(Base.ZeroAddress.selector);
		vaultHarness.removeTokenFromList(address(0));
	}

	function test_RevertIf_notWhitelisted() public {
		vm.prank(user1);
		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		vaultHarness.removeTokenFromList(WAVAX_ADDRESS);
	}
}
