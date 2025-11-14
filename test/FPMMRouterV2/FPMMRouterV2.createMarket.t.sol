// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {Base} from "src/Base.sol";

import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

contract CreateMarketTest is RouterSetUp {
	function test_createMarketWithCollateral() public {
		uint256 ownerBalanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

		vm.startPrank(OWNER);

		IERC20(COLLATERAL_TOKEN).approve(address(fpmmRouter), type(uint256).max);

		(uint256 marketID, ) = fpmmRouter.createMarket(
			COLLATERAL_TOKEN,
			fundingAmount,
			fee,
			outComeSlots,
			""
		);

		vm.stopPrank();

		IFixedProductMarketMaker fpmm = fpmmRouter.getFPMM(marketID);
		assertTrue(address(fpmm) != address(0));

		uint256 ownerBalanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);
		assertEq(ownerBalanceBefore - ownerBalanceAfter, fundingAmount);

		uint256[] memory poolBalances = fpmm.getPoolBalances();

		assertEq(poolBalances.length, 2);
		assertGt(poolBalances[0], 0);
		assertGt(poolBalances[1], 0);

		uint256 lpBalance = fpmm.balanceOf(OWNER);
		assertGt(lpBalance, 0);
	}

	function test_createMarketWithZeroCollateral() public {
		vm.prank(OWNER);
		(uint256 marketID, ) = fpmmRouter.createMarket(
			COLLATERAL_TOKEN,
			fundingAmount,
			fee,
			outComeSlots,
			""
		);

		IFixedProductMarketMaker fpmm = fpmmRouter.getFPMM(marketID);

		assertTrue(address(fpmm) != address(0));

		assertEq(marketID, 0);
	}

	function test_RevertIf_invalidOutcomeSlotCount() public {
		uint256 invalidOutcomeSlotCount = 1;

		vm.startPrank(OWNER);

		vm.expectRevert(Errors.InvalidOutcomeSlotCount.selector);
		fpmmRouter.createMarket(COLLATERAL_TOKEN, fundingAmount, fee, invalidOutcomeSlotCount, "");

		vm.stopPrank();
	}

	function test_RevertIf_notInWhitelist() public {
		vm.expectRevert(Base.NotWhitelisted.selector);
		fpmmRouter.createMarket(COLLATERAL_TOKEN, fundingAmount, fee, 2, "");
	}
}
