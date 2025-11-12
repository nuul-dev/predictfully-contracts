 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {console} from "forge-std/console.sol";
// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

// contract GetMarketUsers is TestHelper {
//     function test_getMarketUsers() public {
//         address[] memory buyers = new address[](2);
//         buyers[0] = randomUser;
//         buyers[1] = randomUser1;

//         console.log(buyers[0]);
//         console.log(buyers[1]);

//         (uint256 marketID,) = _createMarket(question, fundingAmount);

//         _depositInVault(randomUser, fundingAmount);
//         _depositInVault(randomUser1, fundingAmount);

//         _buyOutcomeTokens(marketID, randomUser);
//         _buyOutcomeTokens(marketID, randomUser1);

//         address[] memory users = fpmmRouter.getMarketUsers(marketID);

//         assertEq(users, buyers);
//     }
// }
