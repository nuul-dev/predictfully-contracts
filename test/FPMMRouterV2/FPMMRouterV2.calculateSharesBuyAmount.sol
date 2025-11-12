 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {TestHelper} from "test/FpmmRouterV2/_TestHelper.sol";
// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

// contract CalculateBuyAmountTest is TestHelper {
// 	function test_calculateSharesBuyAmount() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		uint256 sharesAmount = fpmmRouter.calculateSharesBuyAmount(marketID, outcomeIndex, fundingAmount);

// 		assertTrue(sharesAmount > 0);
// 	}

// 	// function test_calculateSharesBuyAmount_with_zero_liquidity() public {
// 	// 	(uint256 marketID, ) = _createMarket(question, 0);

// 	// 	_buyOutcomeTokens(marketID, randomUser);

// 	// 	uint256[10] memory sharesAmount = vault.getUserMarketOutcomeTokens(
// 	// 		randomUser,
// 	// 		marketID
// 	// 	);
// 	// 	assertTrue(sharesAmount[outcomeIndex] > 0);
// 	// }

// 	function test_RevertIf_marketDoesNotExist() public {
// 		vm.expectRevert(Errors.MarketDoesNotExist.selector);
// 		fpmmRouter.calculateSharesBuyAmount(invalidMarketID, outcomeIndex, fundingAmount);
// 	}
// }
