// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {IFixedProductMarketMaker} from "../../src/interfaces/IFixedProductMarketMaker.sol";
import {console} from "forge-std/console.sol";

contract CreateMarketTest is Test {
	FPMMHelper fpmmHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;
	address oracle = owner;

	uint256 outComeSlots = 2;
	uint256 fee = 500;

	bytes32 questionId =
		keccak256(abi.encodePacked(address(0), "Will test testing test"));

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		vm.prank(owner);
		FPMMHelper impl = new FPMMHelper();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmHelper = FPMMHelper(address(proxy));
	}

	function test_createMarketWithZeroCollateral() public {
		vm.prank(owner);
		uint256 marketId = fpmmHelper.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		address marketAddress = fpmmHelper.getMarketAddress(marketId);

		assertEq(marketId, 0);
	}

	function test_createMarketWithCollateral() public {
		uint256 collateralAmount = 1000000000000000000;
		deal(collateralToken, owner, collateralAmount);
		vm.startPrank(owner);
		IERC20(collateralToken).approve(address(fpmmHelper), collateralAmount);

		uint256 marketId = fpmmHelper.createMarket(
			collateralToken,
			collateralAmount,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		address marketAddress = fpmmHelper.getMarketAddress(marketId);

		// Get the first (and only) conditionId using the array getter
		bytes32 conditionId = IFixedProductMarketMaker(marketAddress)
			.conditionIds(0);
		console.log("First conditionId:");
		console.logBytes32(conditionId);

		IERC20(collateralToken).approve(address(fpmmHelper), collateralAmount);

		uint256 marketId2 = fpmmHelper.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			keccak256(
				abi.encodePacked(address(0), "Will test testizxczxcng test")
			),
			outComeSlots
		);

		address marketAddress2 = fpmmHelper.getMarketAddress(marketId2);

		// Get the first (and only) conditionId for second market
		bytes32 conditionId2 = IFixedProductMarketMaker(marketAddress2)
			.conditionIds(0);
		console.log("Second conditionId:");
		console.logBytes32(conditionId2);
	}

	function test_revertIf_zeroAddress() public {
		address zeroAddressCollateralToken = address(0);

		vm.startPrank(owner);

		vm.expectRevert(IFPMMHelper.ZeroAddress.selector);
		fpmmHelper.createMarket(
			zeroAddressCollateralToken,
			0,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		vm.stopPrank();
	}

	function test_revertIf_oracleZeroAddress() public {
		address oracleZeroAddress = address(0);

		vm.startPrank(owner);

		vm.expectRevert(IFPMMHelper.ZeroAddress.selector);
		fpmmHelper.createMarket(
			collateralToken,
			0,
			fee,
			oracleZeroAddress,
			questionId,
			outComeSlots
		);

		vm.stopPrank();
	}

	function test_revertIf_invalidQuestionId() public {
		bytes32 invalidQuestionId = 0;

		vm.startPrank(owner);

		vm.expectRevert(IFPMMHelper.InvalidQuestionId.selector);
		fpmmHelper.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			invalidQuestionId,
			outComeSlots
		);

		vm.stopPrank();
	}

	function test_revertIf_invalidOutcomeSlotCount() public {
		uint256 invalidOutcomeSlotCount = 1;

		vm.startPrank(owner);

		vm.expectRevert(IFPMMHelper.InvalidOutcomeSlotCount.selector);
		fpmmHelper.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			questionId,
			invalidOutcomeSlotCount
		);

		vm.stopPrank();
	}
}
