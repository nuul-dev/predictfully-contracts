// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";

import {IWhitelist} from "../../lib/helpers/src/interfaces/IWhitelist.sol";

import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";
import {console} from "forge-std/console.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

contract SellOutcomeTokensTest is TestHelper {
	function test_sellOutcomeTokens_Success() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_depositInVault(randomUser, fundingAmount);

		_buyOutcomeTokens(marketID, randomUser);

		address marketAddress = fpmmRouter.getMarketAddress(marketID);

		uint256[] memory poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceBefore = poolBalances[outcomeIndex];

		uint256[32] memory usersOutcomeTokensAmount = vault
			.getUserMarketOutcomeTokens(randomUser, marketID);

		vm.prank(owner);
		uint256 tokenSold = fpmmRouter.sellOutcomeTokens(
			marketID,
			usersOutcomeTokensAmount[outcomeIndex],
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceAfter = poolBalances[outcomeIndex];

		assertTrue(tokenSold > 0);
		assertTrue(balanceAfter > balanceBefore);
	}

	function test_RevertIf_marketClosed() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_depositInVault(randomUser, fundingAmount);
		_buyOutcomeTokens(marketID, randomUser);

		bytes32 questionID = keccak256(
			abi.encodePacked(address(owner), question)
		);

		vm.startPrank(owner);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.sellOutcomeTokens(
			marketID,
			outcomeTokensToSell,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_notWhitelisted() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_depositInVault(randomUser, fundingAmount);
		_buyOutcomeTokens(marketID, randomUser);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		fpmmRouter.sellOutcomeTokens(
			marketID,
			outcomeTokensToSell,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_slippageTooHigh() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_depositInVault(randomUser, fundingAmount);
		_buyOutcomeTokens(marketID, randomUser);

		uint256[32] memory usersOutcomeTokensAmount = vault
			.getUserMarketOutcomeTokens(randomUser, marketID);

		uint256 invalidMinReturnAmount = 1e20;

		vm.startPrank(owner);
		vm.expectRevert(Errors.SlippageTooHigh.selector);
		fpmmRouter.sellOutcomeTokens(
			marketID,
			usersOutcomeTokensAmount[outcomeIndex],
			outcomeIndex,
			invalidMinReturnAmount,
			randomUser
		);
		vm.stopPrank();
	}
}
