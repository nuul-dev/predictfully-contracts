// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

contract CalcReturnAmountForTokensTest is TestHelper {
	function test_calcReturnAmountForTokens() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);
		uint256 tokensBought = _buyOutcomeTokens(marketID, msg.sender);

		uint256 returnAmount = fpmmRouter.calcReturnAmountForTokens(
			marketID,
			tokensBought,
			outcomeIndex
		);

		assertTrue(returnAmount > 0);
	}
}
