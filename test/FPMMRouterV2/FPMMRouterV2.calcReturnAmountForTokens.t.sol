// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

contract CalcReturnAmountForTokensTest is TestHelper {
	function test_calcReturnAmountForTokens() public {
		(uint256 marketId, ) = _createMarket(question, fundingAmount);
		uint256 tokensBought = _buyOutcomeTokens(marketId, msg.sender);

		uint256 returnAmount = fpmmRouter.calcReturnAmountForTokens(
			marketId,
			tokensBought,
			outcomeIndex
		);

		assertTrue(returnAmount > 0);
	}
}
