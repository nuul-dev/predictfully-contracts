// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {Base} from "src/Base.sol";

contract GetUserMarketOutcomeTokensTest is VaultSetUp {
	function testFuzz_getUserMarketOutcomeTokens(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		_depositAllTokens(user, amountFuzz);

		uint256[32] memory wAvaxSharesBefore = vault.getUserMarketOutcomeTokens(user, marketID);
		uint256[32] memory pointsSharesBefore = vault.getUserMarketOutcomeTokens(
			user,
			marketID + 1
		);
		uint256[32] memory usdtSharesBefore = vault.getUserMarketOutcomeTokens(user, marketID + 2);

		_decreaseBalancesOnBuyForAllTokens(amountFuzz);

		uint256[32] memory wAvaxSharesAfter = vault.getUserMarketOutcomeTokens(user, marketID);
		uint256[32] memory pointsSharesAfter = vault.getUserMarketOutcomeTokens(user, marketID + 1);
		uint256[32] memory usdtSharesAfter = vault.getUserMarketOutcomeTokens(user, marketID + 2);

		assertEq(wAvaxSharesAfter[marketID] - amountFuzz, wAvaxSharesBefore[marketID]);
		assertEq(pointsSharesAfter[marketID] - amountFuzz, pointsSharesBefore[marketID]);
		assertEq(usdtSharesAfter[marketID] - amountFuzz, usdtSharesBefore[marketID]);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.getUserMarketOutcomeTokens(address(0), marketID);
	}
}
