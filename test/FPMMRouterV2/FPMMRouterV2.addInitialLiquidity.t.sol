// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.27;

import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {console} from "forge-std/console.sol";

contract AddInitialLiquidityTest is RouterHarnessSetUp {
	function test_addInitialLiquidity_Success() public {
		(uint256 marketID, ) = _createMarket(0);

		IFixedProductMarketMaker fpmm = routerHarness.getFPMM(marketID);

		uint256 ownerBalanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);
		uint256 lpTokensBefore = fpmm.balanceOf(OWNER);

		vm.startPrank(OWNER);

		IERC20(COLLATERAL_TOKEN).approve(address(routerHarness), fundingAmount);

		routerHarness.addInitialLiquidity(marketID, fundingAmount, optionsAmount, COLLATERAL_TOKEN);

		vm.stopPrank();

		uint256 ownerBalanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);
		uint256 lpTokensAfter = fpmm.balanceOf(OWNER);

		assertEq(ownerBalanceBefore - ownerBalanceAfter, fundingAmount);

		assertGt(lpTokensAfter, lpTokensBefore);
	}
}
