// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract SetupMarketTest is RouterHarnessSetUp {
	function test_setupMarket() public {
		bytes32 conditionID = _getConditionID();

		vm.prank(OWNER);
		address marketAddress = routerHarness.createMarketContract(
			COLLATERAL_TOKEN,
			conditionID,
			fee
		);

		uint256 testMarketID = 999;

		bytes32 questionID = _getQuestionID(testMarketID);

		vm.prank(OWNER);
		routerHarness.setupMarket(
			testMarketID,
			marketAddress,
			questionID,
			conditionID,
			optionsAmount,
			COLLATERAL_TOKEN
		);

		uint256[] memory positionIDs = routerHarness.markets(testMarketID).positionIDs;

		assertEq(positionIDs.length, optionsAmount);
		assertEq(address(routerHarness.getFPMM(testMarketID)), marketAddress);

		assertEq(
			IERC20(COLLATERAL_TOKEN).allowance(address(routerHarness), marketAddress),
			type(uint256).max
		);
		assertTrue(
			IConditionalTokens(CONDITIONAL_TOKENS).isApprovedForAll(
				address(routerHarness),
				marketAddress
			)
		);
	}

	function _getConditionID() internal returns (bytes32 conditionID) {
		bytes32 questionID = _getQuestionID(0);

		vm.startPrank(address(routerHarness));

		IConditionalTokens(CONDITIONAL_TOKENS).prepareCondition(
			address(routerHarness),
			questionID,
			optionsAmount
		);

		conditionID = IConditionalTokens(CONDITIONAL_TOKENS).getConditionId(
			address(routerHarness),
			questionID,
			optionsAmount
		);

		vm.stopPrank();
	}
}
