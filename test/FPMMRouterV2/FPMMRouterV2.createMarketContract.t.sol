// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

contract CreateMarketContractTest is RouterHarnessSetUp {
	function test_createMarketContract() public {
		bytes32 questionID = _getQuestionID(0);

		vm.startPrank(address(routerHarness));
		IConditionalTokens(CONDITIONAL_TOKENS).prepareCondition(
			address(routerHarness),
			questionID,
			optionsAmount
		);

		bytes32 conditionID = IConditionalTokens(CONDITIONAL_TOKENS).getConditionId(
			address(routerHarness),
			questionID,
			optionsAmount
		);
		vm.stopPrank();

		vm.prank(OWNER);
		address marketAddress = routerHarness.createMarketContract(
			COLLATERAL_TOKEN,
			conditionID,
			fee
		);

		assertTrue(marketAddress != address(0));

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(marketAddress);
		assertEq(address(fpmm.collateralToken()), COLLATERAL_TOKEN);
		assertEq(fpmm.fee(), fee);
	}
}
