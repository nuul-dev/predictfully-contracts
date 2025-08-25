// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {FPMMRouter} from "../../src/FPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {console} from "forge-std/console.sol";
import {Test} from "forge-std/Test.sol";

contract AddToWhitelistTest is Test {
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
		vm.createSelectFork(DevConfig.RPC_URL);

		vm.prank(owner);

		FPMMRouter impl = new FPMMRouter();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));
	}

	function test_addToWhitelistTest() public {
		vm.prank(owner);
		fpmmRouter.addToWhitelist(randomAddress);

		address WhitelistFirstIndex = fpmmRouter.whitelist(1);

		console.log(WhitelistFirstIndex);

		assertEq(WhitelistFirstIndex, randomAddress);
		vm.assumeNoRevert();
		_createMarket();
	}

	function _createMarket() public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), "blablabla blelble")
		);
		uint256 outComeSlots = 2;

		vm.prank(randomAddress);
		marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionId,
			outComeSlots
		);
	}
}
