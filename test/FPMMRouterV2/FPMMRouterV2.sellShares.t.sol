// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {console} from "forge-std/console.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

contract SellSharesTest is RouterSetUp {
	function test_sellOutcomeTokens_Success() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);

		_buyOutcomeTokens(marketID, user1, 0);

		uint256[] memory poolBalances = fpmm.getPoolBalances();
		uint256 balanceBefore = poolBalances[optionID];

		uint256[32] memory usersOutcomeTokensAmount = vault.getUserMarketShares(user1, marketID);

		vm.prank(OWNER);
		uint256 tokenSold = fpmmRouter.sellShares(
			marketID,
			usersOutcomeTokensAmount[optionID],
			optionID,
			minSharesToBuy,
			user1
		);

		poolBalances = fpmm.getPoolBalances();
		uint256 balanceAfter = poolBalances[optionID];

		assertTrue(tokenSold > 0);
		assertTrue(balanceAfter > balanceBefore);
	}

	function test_RevertIf_marketClosed() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);
		_buyOutcomeTokens(marketID, user1, 0);

		vm.startPrank(OWNER);
		fpmmRouter.closeMarket(optionID, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.sellShares(marketID, sharesToSell, optionID, minSharesToBuy, user1);
	}

	function test_RevertIf_notWhitelisted() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);
		_buyOutcomeTokens(marketID, user1, 0);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		fpmmRouter.sellShares(marketID, sharesToSell, optionID, minSharesToBuy, user1);
	}

	function test_RevertIf_slippageTooHigh() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);
		_buyOutcomeTokens(marketID, user1, 0);

		uint256[32] memory usersOutcomeTokensAmount = vault.getUserMarketShares(user1, marketID);

		uint256 invalidMinReturnAmount = 1e20;

		vm.startPrank(OWNER);
		vm.expectRevert(Errors.SlippageTooHigh.selector);
		fpmmRouter.sellShares(
			marketID,
			usersOutcomeTokensAmount[optionID],
			optionID,
			invalidMinReturnAmount,
			user1
		);
		vm.stopPrank();
	}
}
