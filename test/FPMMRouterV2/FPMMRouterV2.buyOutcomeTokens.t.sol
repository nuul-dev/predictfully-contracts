// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {Base} from "src/Base.sol";

contract BuyOutcomeTokensTest is RouterSetUp {
	function test_buyOutcomeTokens() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);

		vm.prank(OWNER);
		uint256 tokensBought = fpmmRouter.buyShares(
			marketID,
			fundingAmount,
			optionID,
			minSharesToBuy,
			user1
		);

		uint256[32] memory userBalanceOnRewarder = vault.getUserMarketShares(user1, marketID);

		assertGt(tokensBought, 0, "Should receive outcome tokens");
		assertEq(
			userBalanceOnRewarder[optionID],
			tokensBought,
			"Rewarder should have received outcome tokens"
		);
	}

	function test_RevertIf_marketClosed() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.startPrank(OWNER);

		fpmmRouter.closeMarket(0, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.buyShares(marketID, fundingAmount, optionID, minSharesToBuy, user1);

		vm.stopPrank();
	}

	function test_RevertIf_notWhitelisted() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Base.NotWhitelisted.selector);
		fpmmRouter.buyShares(marketID, fundingAmount, optionID, minSharesToBuy, user1);
	}
}
