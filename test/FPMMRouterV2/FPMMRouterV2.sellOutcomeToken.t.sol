// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {console} from "forge-std/console.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

contract SellOutcomeTokensTest is RouterSetUp {
	function test_sellOutcomeTokens_Success() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		_buyOutcomeTokens(marketID, randomUser);

		uint256[] memory poolBalances = fpmm.getPoolBalances();
		uint256 balanceBefore = poolBalances[outcomeTokenIndex];

		uint256[32] memory usersOutcomeTokensAmount = vault.getUserMarketOutcomeTokens(
			randomUser,
			marketID
		);

		vm.prank(OWNER);
		uint256 tokenSold = fpmmRouter.sellOutcomeTokens(
			marketID,
			usersOutcomeTokensAmount[outcomeTokenIndex],
			outcomeTokenIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		poolBalances = fpmm.getPoolBalances();
		uint256 balanceAfter = poolBalances[outcomeTokenIndex];

		assertTrue(tokenSold > 0);
		assertTrue(balanceAfter > balanceBefore);
	}

	function test_RevertIf_marketClosed() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);
		_buyOutcomeTokens(marketID, randomUser);

		vm.startPrank(OWNER);
		fpmmRouter.closeMarket(outcomeTokenIndex, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.sellOutcomeTokens(
			marketID,
			outcomeTokensToSell,
			outcomeTokenIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_notWhitelisted() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);
		_buyOutcomeTokens(marketID, randomUser);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		fpmmRouter.sellOutcomeTokens(
			marketID,
			outcomeTokensToSell,
			outcomeTokenIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_slippageTooHigh() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(randomUser, fundingAmount);
		_buyOutcomeTokens(marketID, randomUser);

		uint256[32] memory usersOutcomeTokensAmount = vault.getUserMarketOutcomeTokens(
			randomUser,
			marketID
		);

		uint256 invalidMinReturnAmount = 1e20;

		vm.startPrank(OWNER);
		vm.expectRevert(Errors.SlippageTooHigh.selector);
		fpmmRouter.sellOutcomeTokens(
			marketID,
			usersOutcomeTokensAmount[outcomeTokenIndex],
			outcomeTokenIndex,
			invalidMinReturnAmount,
			randomUser
		);
		vm.stopPrank();
	}
}
