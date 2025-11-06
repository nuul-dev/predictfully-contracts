// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";
import {
	IConditionalTokens
} from "../../src/interfaces/external/IConditionalTokens.sol";
import {
	IFixedProductMarketMaker
} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

import {console} from "forge-std/console.sol";

contract RemoveLiquidityTest is TestHelper {
	function test_removeLiquidity() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(
			question,
			0
		);
		uint256 sharesMinted = _addLiquidity(marketID, owner);

		vm.startPrank(owner);

		uint256 balanceBefore = IERC20(collateralToken).balanceOf(owner);

		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		IERC20(marketAddress).approve(address(fpmmRouter), sharesMinted);

		fpmmRouter.removeLiquidity(marketID, sharesMinted);

		uint256 balanceAfter = IERC20(collateralToken).balanceOf(owner);

		assertGt(balanceAfter, balanceBefore);

		vm.stopPrank();
	}

	function test_removeLiquidity_closedMarket() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(
			question,
			0
		);
		uint256 sharesMinted = _addLiquidity(marketID, owner);

		vm.startPrank(owner);

		uint256 balanceBefore = IERC20(collateralToken).balanceOf(owner);

		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		IERC20(marketAddress).approve(address(fpmmRouter), sharesMinted);

		bytes32 questionID = keccak256(
			abi.encodePacked(address(owner), question)
		);

		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1;
		payouts[1] = 0;

		vm.stopPrank();

		vm.prank(address(fpmmRouter));
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionID,
			payouts
		);

		vm.startPrank(owner);

		fpmmRouter.removeLiquidity(marketID, sharesMinted);

		uint256 balanceAfter = IERC20(collateralToken).balanceOf(owner);

		assertGt(balanceAfter, balanceBefore);

		vm.stopPrank();
	}

	function test_RevertIf_sharesZeroAmount() public {
		uint256 invalidSharesToBurn = 0;

		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.removeLiquidity(marketID, invalidSharesToBurn);
	}

	function test_RevertIf_insufficientBalance() public {
		(uint256 marketID, ) = _createMarket(question, 0);
		uint256 sharesMinted = _addLiquidity(marketID, owner);

		uint256 excessiveShares = sharesMinted + 1e18;

		vm.startPrank(owner);

		vm.expectRevert(Errors.InsufficientBalance.selector);
		fpmmRouter.removeLiquidity(marketID, excessiveShares);

		vm.stopPrank();
	}
}
