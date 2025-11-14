// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {Base} from "src/Base.sol";

contract BalanceOfTest is VaultSetUp {
	function testFuzz_balanceOf(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		uint256 wAvaxBalanceBefore = vault.balanceOf(user1, WAVAX_ADDRESS);
		uint256 pointsBalanceBefore = vault.balanceOf(user1, POINTS_ADDRESS);
		uint256 usdtBalanceBefore = vault.balanceOf(user1, USDT_ADDRESS);

		_depositAllTokens(user1, amountFuzz);

		uint256 wAvaxBalanceAfter = vault.balanceOf(user1, WAVAX_ADDRESS);
		uint256 pointsBalanceAfter = vault.balanceOf(user1, POINTS_ADDRESS);
		uint256 usdtBalanceAfter = vault.balanceOf(user1, USDT_ADDRESS);

		assertEq(wAvaxBalanceAfter - amountFuzz, wAvaxBalanceBefore);
		assertEq(pointsBalanceAfter - amountFuzz, pointsBalanceBefore);
		assertEq(usdtBalanceAfter - amountFuzz, usdtBalanceBefore);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.balanceOf(address(0), POINTS_ADDRESS);
	}

	function test_RevertIf_tokenZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.balanceOf(user1, address(0));
	}
}
