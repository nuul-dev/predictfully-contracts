// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMMultiBinaryRouter.sol";
import "../../src/FPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {IFixedProductMarketMaker} from "../../src/interfaces/IFixedProductMarketMaker.sol";
import {console} from "forge-std/console.sol";

contract CreateMarketTest is Test {
	FPMMMultiBinaryRouter fpmmMultiBinaryRouter;
	FPMMRouter fpmmRouter = FPMMRouter(DevConfig.ROUTER_PROXY);
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;

	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;

	uint256 outComeSlots = 2;
	uint256 fee = 500;

	bytes32[] questionIds = [
		keccak256(abi.encodePacked(address(0), "Will test testing test1")),
		keccak256(abi.encodePacked(address(0), "Will test testing test2")),
		keccak256(abi.encodePacked(address(0), "Will test testing test3"))
	];

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		vm.startPrank(owner);
		FPMMMultiBinaryRouter impl = new FPMMMultiBinaryRouter();
		console.log("Factory Address:", DevConfig.FACTORY);
		console.log("Router Proxy Address:", DevConfig.ROUTER_PROXY);
		bytes memory data = abi.encodeWithSignature("initialize()");
		console.logBytes(data);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		console.log("after proxy");
		fpmmMultiBinaryRouter = FPMMMultiBinaryRouter(address(proxy));
		console.log("after fpmmMultiBinaryRouter");

		fpmmRouter.addToWhitelist(address(fpmmMultiBinaryRouter));
		vm.stopPrank();
	}

	function test_createMarketWithZeroCollateral() public {
		vm.prank(owner);
		uint256[] memory marketIds = fpmmMultiBinaryRouter
			.createMultiBinaryMarket(collateralToken, 0, fee, questionIds);

		assertEq(marketIds.length, questionIds.length);
	}

	function test_createMarketWithCollateral() public {
		uint256 collateralAmount = 1000000000000000000;
		deal(collateralToken, owner, collateralAmount);
		vm.startPrank(owner);
		IERC20(collateralToken).approve(
			address(fpmmMultiBinaryRouter),
			collateralAmount
		);

		uint256[] memory marketIds = fpmmMultiBinaryRouter
			.createMultiBinaryMarket(
				collateralToken,
				collateralAmount / 2,
				fee,
				questionIds
			);

		assertEq(marketIds.length, questionIds.length);
	}
}
