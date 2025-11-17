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

		uint256[32] memory userSharesBalanceBefore = vault.getUserMarketShares(user1, marketID);
		uint256[32] memory user1SharesBalanceBefore = vault.getUserMarketShares(user2, marketID);

		_depositInVault(user1, fundingAmount);
		_depositInVault(user2, fundingAmount);

		uint256 randomUserOutcomeTokensBought = _buyOutcomeTokens(marketID, user1, 0);
		uint256 randomUser1OutcomeTokensBought = _buyOutcomeTokens(marketID, user2, 0);

		uint256[32] memory userSharesBalanceAfter = vault.getUserMarketShares(user1, marketID);
		uint256[32] memory user1SharesBalanceAfter = vault.getUserMarketShares(user2, marketID);

		assertEq(
			userSharesBalanceAfter[0] - randomUserOutcomeTokensBought,
			userSharesBalanceBefore[0]
		);
		assertEq(
			user1SharesBalanceAfter[0] - randomUser1OutcomeTokensBought,
			user1SharesBalanceBefore[0]
		);

		vm.startPrank(OWNER);

		fpmmRouter.closeMarket(optionID, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.buyShares(marketID, fundingAmount, optionID, minSharesToBuy, user1);

		vm.stopPrank();
	}

	function test_RevertIf_notWhitelisted() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);
		vm.prank(user1);
		vm.expectRevert(Base.NotWhitelisted.selector);
		fpmmRouter.closeMarket(optionID, marketID);
	}

	function test_RevertIf_marketAlreadyClose() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.prank(OWNER);
		fpmmRouter.closeMarket(optionID, marketID);

		vm.prank(OWNER);
		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.closeMarket(optionID, marketID);
	}
}
