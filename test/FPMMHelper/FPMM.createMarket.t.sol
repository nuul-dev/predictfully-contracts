pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";

contract CreateMarketTest is Test {
	FPMMHelper fPMMHelper;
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
		vm.createSelectFork(vm.envString("ETHEREUM_RPC_URL"));
		vm.prank(owner);
		fPMMHelper = new FPMMHelper(factory, conditionalTokens);
	}

	function test_createMarket() public {
		vm.prank(owner);
		uint256 marketId = fPMMHelper.createMarket(
			collateralToken,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		address marketAddress = fPMMHelper.getMarketAddress(marketId);

		assertEq(marketId, 0);
	}

	function test_revertIf_zeroAddress() public {
		address zeroAddressCollateralToken = address(0);

		vm.startPrank(owner);

		vm.expectRevert(IFPMMHelper.ZeroAddress.selector);
		fPMMHelper.createMarket(
			zeroAddressCollateralToken,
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
		fPMMHelper.createMarket(
			collateralToken,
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
		fPMMHelper.createMarket(
			collateralToken,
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
		fPMMHelper.createMarket(
			collateralToken,
			fee,
			oracle,
			questionId,
			invalidOutcomeSlotCount
		);

		vm.stopPrank();
	}
}
