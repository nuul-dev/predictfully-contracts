// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";

import {DevConfig} from "test/devConfig.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {Base} from "src/Base.sol";

contract CloseMarketTest is RouterSetUp {
	function test_closeMarket() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		uint256[32] memory userSharesBalanceBefore = vault.getUserMarketOutcomeTokens(
			randomUser,
			marketID
		);
		uint256[32] memory user1SharesBalanceBefore = vault.getUserMarketOutcomeTokens(
			randomUser1,
			marketID
		);

		_depositInVault(randomUser, fundingAmount);
		_depositInVault(randomUser1, fundingAmount);

		uint256 randomUserOutcomeTokensBought = _buyOutcomeTokens(marketID, randomUser);
		uint256 randomUser1OutcomeTokensBought = _buyOutcomeTokens(marketID, randomUser1);

		uint256[32] memory userSharesBalanceAfter = vault.getUserMarketOutcomeTokens(
			randomUser,
			marketID
		);
		uint256[32] memory user1SharesBalanceAfter = vault.getUserMarketOutcomeTokens(
			randomUser1,
			marketID
		);

		assertEq(
			userSharesBalanceAfter[0] - randomUserOutcomeTokensBought,
			userSharesBalanceBefore[0]
		);
		assertEq(
			user1SharesBalanceAfter[0] - randomUser1OutcomeTokensBought,
			user1SharesBalanceBefore[0]
		);

		vm.startPrank(OWNER);

		fpmmRouter.closeMarket(outcomeTokenIndex, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount,
			outcomeTokenIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		vm.stopPrank();
	}

	function test_RevertIf_notWhitelisted() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);
		vm.prank(randomUser);
		vm.expectRevert(Base.NotWhitelisted.selector);
		fpmmRouter.closeMarket(outcomeTokenIndex, marketID);
	}

	function test_RevertIf_marketAlreadyClose() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.prank(OWNER);
		fpmmRouter.closeMarket(outcomeTokenIndex, marketID);

		vm.prank(OWNER);
		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.closeMarket(outcomeTokenIndex, marketID);
	}
}
