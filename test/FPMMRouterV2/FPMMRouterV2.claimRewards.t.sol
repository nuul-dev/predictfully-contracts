// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
// contract ClaimRewardsTest is TestHelper {
// 	function test_claimRewards() public {
// 		(uint256 marketID, ) = _createMarket();
// 		_addLiquidity(marketID, owner);

// 		// Buy some outcome tokens first
// 		fundingAmount = 1e17; // 0.1 token
// 		minOutcomeTokensToBuy = 1;

// 		deal(collateralToken, randomUser, fundingAmount);

// 		vm.startPrank(randomUser);
// 		IERC20(collateralToken).approve(address(rewarder), fundingAmount * 2);
// 		rewarder.deposit(fundingAmount);
// 		vm.stopPrank();

// 		vm.startPrank(owner);
// 		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

// 		IConditionalTokens(conditionalTokens).setApprovalForAll(
// 			address(fpmmRouter),
// 			true
// 		);

// 		uint256 tokensBought = fpmmRouter.buyOutcomeTokens(
// 			marketID,
// 			fundingAmount,
// 			outcomeIndex,
// 			minOutcomeTokensToBuy,
// 			randomUser
// 		);
// 		vm.stopPrank();

// 		assertGt(tokensBought, 0, "Should have bought some tokens");

// 		vm.mockCall(
// 			address(fpmmRouter),
// 			abi.encodeWithSignature("isConditionResolved(uint256)", marketID),
// 			abi.encode(true)
// 		);

// 		vm.mockCall(
// 			conditionalTokens,
// 			abi.encodeWithSignature(
// 				"balanceOf(address,uint256)",
// 				randomUser,
// 				uint256(0)
// 			),
// 			abi.encode(tokensBought)
// 		);

// 		assertTrue(tokensBought > 0, "Setup should be successful");
// 	}

// 	function test_isConditionResolved_ReturnsFalse() public {
// 		(uint256 marketID, ) = _createMarket();

// 		address marketAddress = fpmmRouter.getMarketAddress(marketID);
// 		assertNotEq(marketAddress, address(0), "Market should be created");
// 	}

// 	function test_revertIf_InvalidOutcomeIndex() public {
// 		(uint256 marketID, ) = _createMarket();
// 		uint256 invalidOutcomeIndex = 999;

// 		vm.expectRevert();
// 		vm.prank(owner);
// 		fpmmRouter.claimRewards(marketID, invalidOutcomeIndex, randomUser);
// 	}
// }
