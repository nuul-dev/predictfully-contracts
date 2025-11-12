 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {HarnessSetUp} from "test/FPMMRouterV2/HarnessSetUp.sol";
// import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
// import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// contract SetupMarketTest is HarnessSetUp {
//     function test_setupMarket() public {
//         bytes32 conditionID = _getConditionID();

//         vm.prank(owner);
//         address marketAddress =
//             routerHarness.createMarketContract(collateralToken, conditionID, fee);

//         uint256 testMarketID = 999;

//         vm.prank(owner);
//         routerHarness.setupMarket(
//             testMarketID, marketAddress, questionIDs[0], conditionID, outComeSlots, collateralToken
//         );

//         uint256[] memory positionIDs = routerHarness.markets(testMarketID).positionIDs;

//         assertEq(positionIDs.length, outComeSlots);
//         assertEq(address(routerHarness.getFPMM(testMarketID)), marketAddress);

//         assertEq(
//             IERC20(collateralToken).allowance(address(routerHarness), marketAddress),
//             type(uint256).max
//         );
//         assertTrue(
//             IConditionalTokens(conditionalTokens).isApprovedForAll(
//                 address(routerHarness), marketAddress
//             )
//         );
//     }

//     function _getConditionID() internal returns (bytes32 conditionID) {
//         vm.startPrank(address(routerHarness));

//         IConditionalTokens(conditionalTokens).prepareCondition(
//             address(routerHarness), questionIDs[0], outComeSlots
//         );

//         conditionID = IConditionalTokens(conditionalTokens).getConditionId(
//             address(routerHarness), questionIDs[0], outComeSlots
//         );

//         vm.stopPrank();
//     }
// }
