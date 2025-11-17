// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {console} from "forge-std/console.sol";

contract CheckUsersMarketRewardsTest is RouterSetUp {
	function test_checkUsersMarketRewards() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);
		_depositInVault(user2, fundingAmount);

		uint256 sharesBought = _buyOutcomeTokens(marketID, user1, 0);
		_buyOutcomeTokens(marketID, user2, 1);

		vm.startPrank(OWNER);
		fpmmRouter.closeMarket(0, marketID);

		(bool isWinner1, uint256 tokensAmount1) = fpmmRouter.checkUsersMarketRewards(
			user1,
			marketID,
			0
		);

		(bool isWinner2, uint256 tokensAmount2) = fpmmRouter.checkUsersMarketRewards(
			user2,
			marketID,
			1
		);

		vm.stopPrank();
		assertTrue(isWinner1);
		assertTrue(tokensAmount1 > fpmmRouter.calcCollateralForShares(marketID, sharesBought, 0));

		assertFalse(isWinner2);
		assertEq(tokensAmount2, 0);
	}
}
