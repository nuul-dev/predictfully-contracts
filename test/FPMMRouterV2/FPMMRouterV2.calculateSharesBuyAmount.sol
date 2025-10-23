// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

// contract CalculateBuyAmountTest is TestHelper {
// 	function test_calculateSharesBuyAmount() public {
// 		(uint256 marketID, ) = _createMarket(fundingAmount);

// 		uint256 sharesAmount = fpmmRouter.calculateSharesBuyAmount(
// 			marketID,
// 			outcomeIndex,
// 			fundingAmount
// 		);

// 		assertTrue(sharesAmount > 0);
// 	}

// 	function test_calculateSharesBuyAmount_with_zero_liquidity() public {
// 		(uint256 marketID, ) = _createMarket(0);
// 		_buyOutcomeTokens(marketID);

// 		uint256[10] memory sharesAmount = rewarder.getUserMarketOutcomeTokens(
// 			randomUser,
// 			marketID
// 		);
// 		assertTrue(sharesAmount[outcomeIndex] > 0);
// 	}
// }
