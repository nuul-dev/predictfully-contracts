 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
// import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";

// import {console} from "forge-std/console.sol";

// contract RemoveLiquidityTest is RouterSetUp {
// 	function test_removeLiquidity() public {
// 		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket( 0);
// 		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

// 		vm.startPrank(OWNER);

// 		uint256 balanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

// 		fpmm.approve(address(fpmmRouter), sharesMinted);

// 		fpmmRouter.removeLiquidity(marketID, sharesMinted);

// 		uint256 balanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

// 		assertGt(balanceAfter, balanceBefore);

// 		vm.stopPrank();
// 	}

// 	function test_removeLiquidity_closedMarket() public {
// 		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket( 0);
// 		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

// 		vm.startPrank(OWNER);

// 		uint256 balanceBefore = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

// 		fpmm.approve(address(fpmmRouter), sharesMinted);

// 		bytes32 questionID = keccak256(abi.encodePacked(address(OWNER), question));

// 		uint256[] memory payouts = new uint256[](2);
// 		payouts[0] = 1;
// 		payouts[1] = 0;

// 		vm.stopPrank();

// 		vm.prank(address(fpmmRouter));
// 		IConditionalTokens(CONDITIONAL_TOKENS).reportPayouts(questionID, payouts);

// 		vm.startPrank(OWNER);

// 		fpmmRouter.removeLiquidity(marketID, sharesMinted);

// 		uint256 balanceAfter = IERC20(COLLATERAL_TOKEN).balanceOf(OWNER);

// 		assertGt(balanceAfter, balanceBefore);

// 		vm.stopPrank();
// 	}

// 	function test_RevertIf_sharesZeroAmount() public {
// 		uint256 invalidSharesToBurn = 0;

// 		(uint256 marketID, ) = _createMarket(fundingAmount);

// 		vm.expectRevert(Errors.ZeroAmount.selector);
// 		fpmmRouter.removeLiquidity(marketID, invalidSharesToBurn);
// 	}

// 	function test_RevertIf_insufficientBalance() public {
// 		(uint256 marketID, ) = _createMarket( 0);
// 		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

// 		uint256 excessiveShares = sharesMinted + 1e18;

// 		vm.startPrank(OWNER);

// 		vm.expectRevert(Errors.InsufficientBalance.selector);
// 		fpmmRouter.removeLiquidity(marketID, excessiveShares);

// 		vm.stopPrank();
// 	}
// }
