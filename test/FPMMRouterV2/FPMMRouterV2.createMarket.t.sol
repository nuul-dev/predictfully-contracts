// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

import {Errors} from "src/interfaces/Errors.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

contract CreateMarketTest is TestHelper {
	function test_createMarketWithCollateral() public {
		uint256 ownerBalanceBefore = IERC20(collateralToken).balanceOf(owner);

		vm.startPrank(owner);

		IERC20(collateralToken).approve(address(fpmmRouter), type(uint256).max);

		uint256 marketID = fpmmRouter.createMarket(
			collateralToken,
			fundingAmount,
			fee,
			questionIDs[0],
			2
		);

		vm.stopPrank();

		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		assertTrue(marketAddress != address(0));

		uint256 ownerBalanceAfter = IERC20(collateralToken).balanceOf(owner);
		assertEq(ownerBalanceBefore - ownerBalanceAfter, fundingAmount);

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(marketAddress);
		uint256[] memory poolBalances = fpmm.getPoolBalances();

		assertEq(poolBalances.length, 2);
		assertGt(poolBalances[0], 0);
		assertGt(poolBalances[1], 0);

		uint256 lpBalance = fpmm.balanceOf(owner);
		assertGt(lpBalance, 0);
	}

	function test_createMarketWithZeroCollateral() public {
		vm.prank(owner);
		(uint256 marketID, ) = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionIDs[0],
			outComeSlots
		);

		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		assertTrue(marketAddress != address(0));

		assertEq(marketID, 0);
	}

	function test_RevertIf_invalidQuestionID() public {
		bytes32 invalidQuestionID = 0;

		vm.startPrank(owner);

		vm.expectRevert(Errors.InvalidQuestionID.selector);
		fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			invalidQuestionID,
			outComeSlots
		);

		vm.stopPrank();
	}

	function test_RevertIf_invalidOutcomeSlotCount() public {
		uint256 invalidOutcomeSlotCount = 1;

		vm.startPrank(owner);

		vm.expectRevert(Errors.InvalidOutcomeSlotCount.selector);
		fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionIDs[0],
			invalidOutcomeSlotCount
		);

		vm.stopPrank();
	}

	function test_RevertIf_notInWithelist() public {
		vm.expectRevert(Errors.NotWhitelisted.selector);
		fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionIDs[0],
			outComeSlots
		);
	}
}
