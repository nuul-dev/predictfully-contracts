 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
// import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
// import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

// contract CreateMarketContractTest is HarnessSetUp {
// 	function test_createMarketContract() public {
// 		vm.startPrank(address(routerHarness));
// 		IConditionalTokens(CONDITIONAL_TOKENS).prepareCondition(
// 			address(routerHarness),
// 			questionIDs[0],
// 			outComeSlots
// 		);

// 		bytes32 conditionID = IConditionalTokens(CONDITIONAL_TOKENS).getConditionId(
// 			address(routerHarness),
// 			questionIDs[0],
// 			outComeSlots
// 		);
// 		vm.stopPrank();

// 		vm.prank(OWNER);
// 		address marketAddress = routerHarness.createMarketContract(
// 			COLLATERAL_TOKEN,
// 			conditionID,
// 			fee
// 		);

// 		assertTrue(marketAddress != address(0));

// 		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(marketAddress);
// 		assertEq(address(fpmm.collateralToken()), COLLATERAL_TOKEN);
// 		assertEq(fpmm.fee(), fee);
// 	}
// }
