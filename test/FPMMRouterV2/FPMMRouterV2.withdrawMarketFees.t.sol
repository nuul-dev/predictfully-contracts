// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import {Test} from "forge-std/Test.sol";
// import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
// import {Errors} from "../../src/interfaces/Errors.sol";
// import {DevConfig} from "../../test/devConfig.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";
// contract WithdrawMarketFeesTest is Test {
// 	FPMMRouterV2 fpmmRouter;
// 	address owner = DevConfig.OWNER;
// 	address collateralToken = DevConfig.COLLATERAL_TOKEN;
// 	address factory = DevConfig.FACTORY;
// 	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
// 	Whitelist whitelist;
// 	function setUp() public {
// 		vm.createSelectFork(DevConfig.RPC_URL);
// 		vm.prank(owner);
// 		FPMMRouterV2 impl = new FPMMRouterV2(
// 			DevConfig.FACTORY,
// 			DevConfig.CONDITIONAL_TOKENS,
// 			DevConfig.POINTS_ADDRESS
// 		);

// 		bytes memory data = abi.encodeWithSignature(
// 			"initialize(address)",
// 			owner,
// 			0x0008496E2f6862e4fA69805BfC2a27D267dfeB23
// 		);
// 		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
// 		fpmmRouter = FPMMRouterV2(address(proxy));

// 		deal(
// 			collateralToken,
// 			address(fpmmRouter),
// 			1000000000000000000 * 10 ** 6
// 		); // 1,000,000 USDC
// 	}

// 	function test_revertIf_MarketDoesNotExist() public {
// 		uint256 invalidMarketID = 12;

// 		vm.prank(owner);
// 		vm.expectRevert(Errors.MarketDoesNotExist.selector);
// 		fpmmRouter.withdrawMarketFees(invalidMarketID);
// 	}
// }
