// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract AddToWhiteListTest is Test {
	FPMMRouter fpmmRouter;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomAddress = DevConfig.RANDOM_USER;

	uint256 returnAmount = 10000000;
	uint256 outcomeIndex = 1;
	uint256 maxOutcomeTokensToSell = 100000000;

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		vm.prank(owner);

		FPMMRouter impl = new FPMMRouter();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));
	}

	function test_addToWhiteListTest() public {
		address whiteListZeroIndex = fpmmRouter.whiteList(0);

		console.log(whiteListZeroIndex);

		vm.prank(owner);
		fpmmRouter.addToWhiteList(randomAddress);

		address whiteListFirstIndex = fpmmRouter.whiteList(1);

		console.log(whiteListFirstIndex);

		assertEq(whiteListFirstIndex, randomAddress);
	}
}
