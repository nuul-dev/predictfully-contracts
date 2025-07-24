// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMMultiBinaryRouter.sol";
import "../../src/FPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {IFixedProductMarketMaker} from "../../src/interfaces/IFixedProductMarketMaker.sol";
import {console} from "forge-std/console.sol";

contract CloseMultiBinaryMarketTest is Test {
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

		bytes memory data = abi.encodeWithSignature("initialize()");

		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);

		fpmmMultiBinaryRouter = FPMMMultiBinaryRouter(address(proxy));

		fpmmRouter.addToWhitelist(address(fpmmMultiBinaryRouter));
		vm.stopPrank();
	}

	function test_closeMultiBinaryMarket() public {
		vm.prank(owner);
		uint256[] memory marketIds = _createMarketWithCollateral();

		vm.startPrank(owner);
		IFPMMMultiBinaryRouter.ClosingMarketData[]
			memory marketsToClose = new IFPMMMultiBinaryRouter.ClosingMarketData[](
				marketIds.length
			);
		for (uint256 i = 0; i < marketIds.length; i++) {
			marketsToClose[i] = IFPMMMultiBinaryRouter.ClosingMarketData({
				questionId: questionIds[i],
				outcomeIndexToPayout: 0,
				marketId: marketIds[i]
			});
		}

		fpmmRouter.buyOutcomeTokens(
			marketIds[0],
			1000000000000000000,
			1,
			1,
			owner
		);

		fpmmMultiBinaryRouter.closeMultiBinaryMarket(marketsToClose);

		vm.expectRevert(IFPMMRouter.MarketAlreadyClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketIds[0],
			1000000000000000000,
			1,
			1,
			owner
		);
		vm.stopPrank();
	}

	function _createMarketWithCollateral()
		internal
		returns (uint256[] memory marketIds)
	{
		uint256 collateralAmount = 1000000000000000000;
		deal(collateralToken, owner, collateralAmount);
		vm.startPrank(owner);
		IERC20(collateralToken).approve(
			address(fpmmMultiBinaryRouter),
			collateralAmount
		);

		marketIds = fpmmMultiBinaryRouter.createMultiBinaryMarket(
			collateralToken,
			collateralAmount / 2,
			fee,
			questionIds
		);
		vm.stopPrank();
	}
}
