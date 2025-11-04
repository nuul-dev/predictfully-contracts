// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import "forge-std/Test.sol";
// import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
// import {Errors} from "../../src/interfaces/Errors.sol";
// import {IVault} from "../../src/interfaces/external/IVault.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {DevConfig} from "../../test/devConfig.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
// import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";

// import {console} from "forge-std/console.sol";

// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

// contract CreateMultiBinaryMarketTest is TestHelper {
// 	function test_createMarketWithZeroCollateral() public {
// 		vm.prank(owner);
// 		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionIDs[0]
// 		);

// 		assertEq(marketIDs.length, questionIDs.length);
// 	}

// 	function test_createMarketWithCollateral() public {
// 		deal(collateralToken, owner, fundingAmount);
// 		vm.startPrank(owner);
// 		IERC20(collateralToken).approve(address(fpmmRouter), type(uint256).max);

// 		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			fundingAmount / 2,
// 			fee,
// 			questionIDs[0]
// 		);

// 		assertEq(marketIDs.length, questionIDs.length);
// 		vm.stopPrank();
// 	}
// }
