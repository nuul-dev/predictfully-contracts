// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";

import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

import {OwnableUpgradeable} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";

contract WithdrawMarketFeesTest is TestHelper {
	// function test_withdrawMarketFees() public {
	// 	(uint256 marketID, ) = _createMarket(question, fundingAmount);
	// 	uint256 feeAmount = 0;

	// 	_buyOutcomeTokens(marketID, randomUser);

	// 	vm.prank(owner);
	// 	feeAmount = fpmmRouter.withdrawMarketFees(marketID);

	// 	assertGt(feeAmount, zeroAmount);
	// }

	function test_revertIf_marketDoesNotExist() public {
		vm.prank(owner);
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.withdrawMarketFees(invalidMarketID);
	}

	function test_RevertIf_notOwner() public {
		vm.startPrank(randomUser);

		vm.expectRevert(
			abi.encodeWithSelector(
				OwnableUpgradeable.OwnableUnauthorizedAccount.selector,
				randomUser
			)
		);
		fpmmRouter.withdrawMarketFees(invalidMarketID);

		vm.stopPrank();
	}
}
