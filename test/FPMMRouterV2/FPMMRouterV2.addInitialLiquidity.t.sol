// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.24;

import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {console} from "forge-std/console.sol";

contract AddInitialLiquidityTest is HarnessSetUp {
	function test_addInitialLiquidity_Success() public {
		(uint256 marketID, ) = _createMarket(question, 0);

		address marketAddress = routerHarness.getMarketAddress(marketID);
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(marketAddress);

		uint256 ownerBalanceBefore = IERC20(collateralToken).balanceOf(owner);
		uint256 lpTokensBefore = fpmm.balanceOf(owner);

		vm.startPrank(owner);

		IERC20(collateralToken).approve(address(routerHarness), fundingAmount);

		routerHarness.addInitialLiquidity(
			marketID,
			fundingAmount,
			outComeSlots,
			collateralToken
		);

		vm.stopPrank();

		uint256 ownerBalanceAfter = IERC20(collateralToken).balanceOf(owner);
		uint256 lpTokensAfter = fpmm.balanceOf(owner);

		assertEq(ownerBalanceBefore - ownerBalanceAfter, fundingAmount);

		assertGt(lpTokensAfter, lpTokensBefore);
	}
}
