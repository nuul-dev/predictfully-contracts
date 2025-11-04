// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

import {Errors} from "src/interfaces/Errors.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {console} from "forge-std/console.sol";

contract CreateMarketTest is TestHelper {
	function test_createMarketWithCollateral() public {
		IERC20(collateralToken).approve(address(fpmmRouter), type(uint256).max);

		vm.prank(owner);
		uint256 marketID2 = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			keccak256(
				abi.encodePacked(address(0), "Will test testizxczxcng test")
			),
			2
		);

		address marketAddress2 = fpmmRouter.getMarketAddress(marketID2);

		// Get the first (and only) conditionID for second market
		bytes32 conditionID2 = IFixedProductMarketMaker(marketAddress2)
			.conditionIds(0);
		console.log("Second conditionID:");
		console.logBytes32(conditionID2);
	}

	function test_createMarketWithZeroCollateral() public {
		vm.prank(owner);
		uint256 marketID = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionIDs[0],
			outComeSlots
		);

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
