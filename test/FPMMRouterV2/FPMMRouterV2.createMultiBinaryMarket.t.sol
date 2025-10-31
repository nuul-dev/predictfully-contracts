// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import "forge-std/Test.sol";
// import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
// import {Errors} from "../../src/interfaces/Errors.sol";
// import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {DevConfig} from "../../test/devConfig.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
// import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";

// import {console} from "forge-std/console.sol";

// contract CreateMultiBinaryMarketTest is Test {
// 	FPMMRouterV2 fpmmRouter = FPMMRouterV2(DevConfig.ROUTER_PROXY);
// 	address owner = DevConfig.OWNER;
// 	address collateralToken = DevConfig.COLLATERAL_TOKEN;
// 	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);
// 	Whitelist whitelist;
// 	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
// 	address randomUser = DevConfig.RANDOM_USER;

// 	uint256 outComeSlots = 2;
// 	uint256 fee = 500;

// 	bytes32[] questionIDs = [
// 		keccak256(abi.encodePacked(address(0), "Will test testing test1")),
// 		keccak256(abi.encodePacked(address(0), "Will test testing test2")),
// 		keccak256(abi.encodePacked(address(0), "Will test testing test3"))
// 	];

// 	function setUp() public {
// 		vm.createSelectFork(DevConfig.RPC_URL);

// 		vm.startPrank(owner);
// 		whitelist = new Whitelist();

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

// 		fpmmRouter.setWhitelistContract(
// 			0x0008496E2f6862e4fA69805BfC2a27D267dfeB23
// 		);
// 		fpmmRouter.setRewarder(address(rewarder));

// 		rewarder.setRouterAddress(address(fpmmRouter));
// 		rewarder.setConditionalTokens(address(conditionalTokens));
// 		rewarder.addToWhitelist(address(fpmmRouter));
// 		rewarder.addToWhitelist(owner);

// 		vm.stopPrank();
// 		vm.startPrank(address(rewarder));

// 		IConditionalTokens(conditionalTokens).setApprovalForAll(
// 			address(fpmmRouter),
// 			true
// 		);

// 		IConditionalTokens(conditionalTokens).setApprovalForAll(
// 			address(conditionalTokens),
// 			true
// 		);

// 		deal(
// 			collateralToken,
// 			address(fpmmRouter),
// 			1000000000000000000 * 10 ** 6
// 		);
// 		vm.stopPrank();
// 	}

// 	function test_createMarketWithZeroCollateral() public {
// 		vm.prank(owner);
// 		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionIDs
// 		);

// 		assertEq(marketIDs.length, questionIDs.length);
// 	}

// 	function test_createMarketWithCollateral() public {
// 		uint256 collateralAmount = 1000000000000000000;
// 		deal(collateralToken, owner, collateralAmount);
// 		vm.startPrank(owner);
// 		IERC20(collateralToken).approve(address(fpmmRouter), collateralAmount);

// 		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			collateralAmount / 2,
// 			fee,
// 			questionIDs
// 		);

// 		assertEq(marketIDs.length, questionIDs.length);
// 		vm.stopPrank();
// 	}
// }
