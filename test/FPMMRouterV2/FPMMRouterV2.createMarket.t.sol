// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
// import {Errors} from "../../src/interfaces/Errors.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";
// import {DevConfig} from "../../test/devConfig.sol";

// import {console} from "forge-std/console.sol";

// contract CreateMarketTest is TestHelper {
// 	function test_createMarketWithCollateral() public {
// 		deal(collateralToken, owner, fundingAmount);
// 		vm.startPrank(owner);
// 		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

// 		bytes32 questionID = keccak256(
// 			abi.encodePacked(address(owner), question)
// 		);

// 		uint256 marketID = fpmmRouter.createMarket(
// 			collateralToken,
// 			fundingAmount,
// 			fee,
// 			questionID,
// 			outcomeIndex
// 		);

// 		address marketAddress = fpmmRouter.getMarketAddress(marketID);

// 		IERC20(collateralToken).approve(address(fpmmRouter), collateralAmount);

// 		uint256 marketID2 = fpmmRouter.createMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			keccak256(
// 				abi.encodePacked(address(0), "Will test testizxczxcng test")
// 			),
// 			outcomeIndex
// 		);

// 		address marketAddress2 = fpmmRouter.getMarketAddress(marketID2);

// 		// Get the first (and only) conditionID for second market
// 		bytes32 conditionID2 = IFixedProductMarketMaker(marketAddress2)
// 			.conditionIds(0);
// 		console.log("Second conditionID:");
// 		console.logBytes32(conditionID2);
// 	}

// 	function test_createMarketWithZeroCollateral() public {
// 		vm.prank(owner);
// 		uint256 marketID = fpmmRouter.createMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionID,
// 			outcomeIndex
// 		);

// 		assertEq(marketID, 0);
// 	}

// 	function test_revertIf_invalidQuestionID() public {
// 		bytes32 invalidQuestionID = 0;

// 		vm.startPrank(owner);

// 		vm.expectRevert(Errors.InvalidQuestionID.selector);
// 		fpmmRouter.createMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			invalidQuestionID,
// 			outcomeIndex
// 		);

// 		vm.stopPrank();
// 	}

// 	function test_revertIf_invalidOutcomeSlotCount() public {
// 		uint256 invalidOutcomeSlotCount = 1;

// 		vm.startPrank(owner);

// 		vm.expectRevert(Errors.InvalidOutcomeSlotCount.selector);
// 		fpmmRouter.createMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionID,
// 			invalidOutcomeSlotCount
// 		);

// 		vm.stopPrank();
// 	}

// 	function test_createMarket_reverts_if_not_in_whitelist() public {
// 		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
// 		fpmmRouter.createMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionID,
// 			outcomeIndex
// 		);
// 	}
// }
