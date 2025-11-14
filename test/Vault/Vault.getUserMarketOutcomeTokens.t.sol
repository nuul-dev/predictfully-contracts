// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {VaultSetUp} from "test/Vault/VaultSetUp.t.sol";

import {IVaultErrors} from "src/interfaces/Vault/IVaultErrors.sol";

import {Base} from "src/Base.sol";

contract GetUserMarketSharesTest is VaultSetUp {
	function testFuzz_getUserMarketShares(uint256 amountFuzz) public {
		vm.assume(amountFuzz > 0);

		_depositAllTokens(user1, amountFuzz);

		uint256[32] memory wAvaxSharesBefore = vault.getUserMarketShares(user1, marketID);
		uint256[32] memory pointsSharesBefore = vault.getUserMarketShares(user1, marketID + 1);
		uint256[32] memory usdtSharesBefore = vault.getUserMarketShares(user1, marketID + 2);

		_decreaseBalancesOnBuyForAllTokens(amountFuzz);

		uint256[32] memory wAvaxSharesAfter = vault.getUserMarketShares(user1, marketID);
		uint256[32] memory pointsSharesAfter = vault.getUserMarketShares(user1, marketID + 1);
		uint256[32] memory usdtSharesAfter = vault.getUserMarketShares(user1, marketID + 2);

		assertEq(wAvaxSharesAfter[marketID] - amountFuzz, wAvaxSharesBefore[marketID]);
		assertEq(pointsSharesAfter[marketID] - amountFuzz, pointsSharesBefore[marketID]);
		assertEq(usdtSharesAfter[marketID] - amountFuzz, usdtSharesBefore[marketID]);
	}

	function test_RevertIf_userZeroAddress() public {
		vm.expectRevert(Base.ZeroAddress.selector);
		vault.getUserMarketShares(address(0), marketID);
	}
}
