// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IWhitelist} from "../../lib/helpers/src/interfaces/IWhitelist.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";
import {console} from "forge-std/console.sol";

contract CreateMarketTest is Test {
	FPMMRouterV2 fpmmRouter;
	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);
	Whitelist whitelist;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;

	uint256 outComeSlots = 2;
	uint256 fee = 500;

	bytes32 questionId =
		keccak256(abi.encodePacked(address(0), "Will test testing test"));

	function setUp() public {
		vm.createSelectFork(DevConfig.RPC_URL);

		vm.startPrank(owner);

		Whitelist whitelistImpl = new Whitelist();
		bytes memory whitelistData = abi.encodeWithSignature("initialize()");
		ERC1967Proxy whitelistProxy = new ERC1967Proxy(
			address(whitelistImpl),
			whitelistData
		);
		whitelist = Whitelist(address(whitelistProxy));

		FPMMRouterV2 impl = new FPMMRouterV2(
			DevConfig.FACTORY,
			DevConfig.CONDITIONAL_TOKENS,
			DevConfig.POINTS_ADDRESS
		);

		bytes memory data = abi.encodeWithSignature(
			"initialize(address,address,address)",
			owner,
			address(whitelist),
			address(rewarder)
		);

		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);

		fpmmRouter = FPMMRouterV2(address(proxy));
		fpmmRouter.setRewarder(address(rewarder));

		rewarder.setRouterAddress(address(fpmmRouter));
		rewarder.setConditionalTokens(address(conditionalTokens));
		rewarder.addToWhitelist(address(fpmmRouter));
		rewarder.addToWhitelist(owner);

		vm.stopPrank();

		vm.prank(address(rewarder));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		vm.prank(address(rewarder));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(conditionalTokens),
			true
		);

		deal(
			collateralToken,
			address(fpmmRouter),
			1000000000000000000 * 10 ** 6
		); // 1,000,000
	}

	function test_createMarketWithZeroCollateral() public {
		vm.prank(owner);
		uint256 marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionId,
			outComeSlots
		);

		assertEq(marketId, 0);
	}

	function test_createMarketWithCollateral() public {
		uint256 collateralAmount = 1000000000000000000;
		deal(collateralToken, owner, collateralAmount);
		vm.startPrank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), collateralAmount);

		uint256 marketId = fpmmRouter.createMarket(
			collateralToken,
			collateralAmount,
			fee,
			questionId,
			outComeSlots
		);

		address marketAddress = fpmmRouter.getMarketAddress(marketId);

		// Get the first (and only) conditionId using the array getter
		bytes32 conditionId = IFixedProductMarketMaker(marketAddress)
			.conditionIds(0);
		console.log("First conditionId:");
		console.logBytes32(conditionId);

		IERC20(collateralToken).approve(address(fpmmRouter), collateralAmount);

		uint256 marketId2 = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			keccak256(
				abi.encodePacked(address(0), "Will test testizxczxcng test")
			),
			outComeSlots
		);

		address marketAddress2 = fpmmRouter.getMarketAddress(marketId2);

		// Get the first (and only) conditionId for second market
		bytes32 conditionId2 = IFixedProductMarketMaker(marketAddress2)
			.conditionIds(0);
		console.log("Second conditionId:");
		console.logBytes32(conditionId2);
	}

	function test_revertIf_invalidQuestionId() public {
		bytes32 invalidQuestionId = 0;

		vm.startPrank(owner);

		vm.expectRevert(Errors.InvalidQuestionId.selector);
		fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			invalidQuestionId,
			outComeSlots
		);

		vm.stopPrank();
	}

	function test_revertIf_invalidOutcomeSlotCount() public {
		uint256 invalidOutcomeSlotCount = 1;

		vm.startPrank(owner);

		vm.expectRevert(Errors.InvalidOutcomeSlotCount.selector);
		fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionId,
			invalidOutcomeSlotCount
		);

		vm.stopPrank();
	}

	function test_createMarket_reverts_if_not_in_whitelist() public {
		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionId,
			outComeSlots
		);
	}
}
