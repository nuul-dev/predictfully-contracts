 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import "forge-std/Test.sol";
// import {FPMMRouterV2} from "src/FPMMRouterV2.sol";
// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {IVault} from "src/interfaces/Vault/IVault.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {DevConfig} from "test/devConfig.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
// import {Whitelist} from "helpers/src/Whitelist.sol";
// import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

// import {console} from "forge-std/console.sol";

// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

// contract CreateMultiBinaryMarketTest is TestHelper {
// 	function test_createMarketWithZeroCollateral() public {
// 		vm.prank(owner);

// 		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionIDs
// 		);

// 		assertEq(marketIDs.length, questionIDs.length);

// 		for (uint256 i = 0; i < marketIDs.length; i++) {
// 			IFixedProductMarketMaker fpmm = fpmmRouter.getFPMM(marketIDs[i]);
// 			uint256[] memory poolBalances = fpmm.getPoolBalances();

// 			assertTrue(address(fpmm) != address(0));
// 			assertEq(poolBalances.length, 2);

// 			assertEq(poolBalances[0], 0);
// 			assertEq(poolBalances[1], 0);
// 		}
// 	}

// 	function test_createMarketWithCollateral() public {
// 		uint256 totalFundingNeeded = fundingAmount * questionIDs.length;
// 		deal(collateralToken, owner, totalFundingNeeded);

// 		vm.startPrank(owner);

// 		IERC20(collateralToken).approve(address(fpmmRouter), type(uint256).max);

// 		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			fundingAmount,
// 			fee,
// 			questionIDs
// 		);

// 		vm.stopPrank();

// 		assertEq(marketIDs.length, questionIDs.length);

// 		for (uint256 i = 0; i < marketIDs.length; i++) {
// 			IFixedProductMarketMaker fpmm = fpmmRouter.getFPMM(marketIDs[i]);

// 			assertTrue(address(fpmm) != address(0));

// 			uint256[] memory poolBalances = fpmm.getPoolBalances();

// 			assertEq(poolBalances.length, 2);
// 			assertGt(poolBalances[0] + poolBalances[1], 0);
// 		}
// 	}
// }
