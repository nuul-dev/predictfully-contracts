// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";
import {Base} from "src/Base.sol";

import {console} from "forge-std/console.sol";

contract RemoveLiquidity is RouterSetUp {
	function test_RemovesLiquidityAndReturnsCollateral() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(0);
		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

		vm.startPrank(OWNER);

		uint256 collateralBalanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

		uint256 minCollateralToReceive = (fundingAmount * 95) / 100;

		fpmm.approve(address(fpmmRouter), sharesMinted);

		fpmmRouter.removeLiquidity(marketID, minCollateralToReceive);

		uint256 collateralBalanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

		// Проверяем что получили минимум то что запросили
		assertGe(collateralBalanceAfter, collateralBalanceBefore + minCollateralToReceive);
		// Проверяем что получили примерно столько же сколько вложили (95-100%)
		assertGe(collateralBalanceAfter - collateralBalanceBefore, (fundingAmount * 95) / 100);
		assertLe(collateralBalanceAfter - collateralBalanceBefore, fundingAmount);

		vm.stopPrank();
	}

	function test_RemovesLiquidityFromClosedMarket() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(0);
		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

		vm.startPrank(OWNER);

		uint256 collateralBalanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

		uint256 minCollateralToReceive = (fundingAmount * 95) / 100;

		fpmm.approve(address(fpmmRouter), sharesMinted);

		bytes32 questionID = _getQuestionID(marketID);

		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1;
		payouts[1] = 0;

		vm.stopPrank();

		vm.prank(address(fpmmRouter));
		IConditionalTokens(CONDITIONAL_TOKENS).reportPayouts(questionID, payouts);

		vm.startPrank(OWNER);

		fpmmRouter.removeLiquidity(marketID, minCollateralToReceive);

		uint256 collateralBalanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

		assertGe(collateralBalanceAfter, collateralBalanceBefore + minCollateralToReceive);
		assertGe(collateralBalanceAfter - collateralBalanceBefore, (fundingAmount * 95) / 100);
		assertLe(collateralBalanceAfter - collateralBalanceBefore, fundingAmount);

		vm.stopPrank();
	}

	function test_RemovesLiquidityWithUnbalancedPool() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(fundingAmount);
		uint256 sharesMinted = fpmm.balanceOf(OWNER);

		vm.startPrank(OWNER);
		deal(COLLATERAL_TOKEN, OWNER, fundingAmount * 2);
		IERC20(COLLATERAL_TOKEN).approve(address(vault), fundingAmount * 2);
		vault.deposit(fundingAmount * 2, COLLATERAL_TOKEN);
		fpmmRouter.buyShares(marketID, fundingAmount, 0, 1, OWNER);
		vm.stopPrank();

		vm.startPrank(OWNER);

		uint256 collateralBalanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);
		uint256[] memory positionIDs = fpmmRouter.getPositionIDs(marketID);
		uint256[] memory outcomeBalancesBefore = new uint256[](positionIDs.length);

		for (uint256 i = 0; i < positionIDs.length; i++) {
			outcomeBalancesBefore[i] = IConditionalTokens(CONDITIONAL_TOKENS).balanceOf(
				OWNER,
				positionIDs[i]
			);
		}

		uint256 minCollateralToReceive = 1;

		fpmm.approve(address(fpmmRouter), sharesMinted);

		fpmmRouter.removeLiquidity(marketID, minCollateralToReceive);

		uint256 collateralBalanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

		assertGe(collateralBalanceAfter, collateralBalanceBefore + minCollateralToReceive);
		assertGt(collateralBalanceAfter, collateralBalanceBefore);

		bool receivedOutcomeTokens = false;
		for (uint256 i = 0; i < positionIDs.length; i++) {
			uint256 outcomeBalanceAfter = IConditionalTokens(CONDITIONAL_TOKENS).balanceOf(
				OWNER,
				positionIDs[i]
			);
			if (outcomeBalanceAfter > outcomeBalancesBefore[i]) {
				receivedOutcomeTokens = true;
				break;
			}
		}

		assertTrue(receivedOutcomeTokens, "Should receive outcome tokens from unbalanced pool");

		vm.stopPrank();
	}

	function test_RevertIf_CollateralZeroAmount() public {
		uint256 invalidCollateral = 0;

		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Base.ZeroAmount.selector);
		fpmmRouter.removeLiquidity(marketID, invalidCollateral);
	}

	function test_RevertIf_InsufficientLPBalance() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(0);
		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

		vm.startPrank(OWNER);

		uint256 excessiveShares = sharesMinted + 1e18;

		fpmm.approve(address(fpmmRouter), excessiveShares);

		vm.expectRevert();
		fpmmRouter.removeLiquidity(marketID, fundingAmount * 10);

		vm.stopPrank();
	}

	function test_RevertIf_NoApproval() public {
		(uint256 marketID, ) = _createMarket(0);
		_addLiquidity(marketID, OWNER);

		vm.startPrank(OWNER);

		uint256 minCollateralToReceive = (fundingAmount * 95) / 100;

		vm.expectRevert();
		fpmmRouter.removeLiquidity(marketID, minCollateralToReceive);

		vm.stopPrank();
	}

	function test_RevertIf_InsufficientCollateralReceived() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(0);
		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

		vm.startPrank(OWNER);

		uint256 tooMuchCollateral = fundingAmount * 2;

		fpmm.approve(address(fpmmRouter), sharesMinted);

		vm.expectRevert();
		fpmmRouter.removeLiquidity(marketID, tooMuchCollateral);

		vm.stopPrank();
	}
}
