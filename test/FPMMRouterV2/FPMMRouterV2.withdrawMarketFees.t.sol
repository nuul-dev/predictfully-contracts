// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";

import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";

contract WithdrawMarketFeesTest is RouterSetUp {
	function test_withdrawMarketFees() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_generateFee(marketID);

		vm.prank(OWNER);
		uint256 feeAmount = fpmmRouter.withdrawMarketFees(marketID);

		assertGt(feeAmount, 0);
	}

	function test_revertIf_marketDoesNotExist() public {
		vm.prank(OWNER);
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

	function _generateFee(uint256 marketID) internal {
		_depositInVault(randomUser, fundingAmount * 3);

		vm.prank(OWNER);
		fpmmRouter.buyShares(
			marketID,
			fundingAmount / 2,
			optionID,
			minOutcomeTokensToBuy,
			randomUser
		);

		uint256[32] memory usersOutcomeTokens = vault.getUserMarketShares(randomUser, marketID);

		vm.prank(OWNER);
		fpmmRouter.sellShares(
			marketID,
			usersOutcomeTokens[optionID] / 2,
			optionID,
			minOutcomeTokensToBuy,
			randomUser
		);

		vm.prank(OWNER);
		fpmmRouter.buyShares(
			marketID,
			fundingAmount / 2,
			optionID,
			minOutcomeTokensToBuy,
			randomUser
		);
	}
}
