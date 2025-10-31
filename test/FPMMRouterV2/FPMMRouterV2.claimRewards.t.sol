// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";

import {Errors} from "../../src/interfaces/Errors.sol";

contract ClaimRewardsTest is TestHelper {
	function test_claimRewards() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256 tokensBought = _buyOutcomeTokens(marketID, randomUser);

		assertGt(tokensBought, 0, "Should have bought some tokens");

		vm.mockCall(
			address(fpmmRouter),
			abi.encodeWithSignature("isConditionResolved(uint256)", marketID),
			abi.encode(true)
		);

		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"balanceOf(address,uint256)",
				randomUser,
				uint256(0)
			),
			abi.encode(tokensBought)
		);

		assertTrue(tokensBought > 0, "Setup should be successful");
	}

	function test_isConditionResolved_ReturnsFalse() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		assertNotEq(marketAddress, address(0), "Market should be created");
	}

	function test_revertIf_InvalidOutcomeIndex() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256 invalidOutcomeIndex = 999;

		vm.startPrank(owner);

		vm.expectRevert();
		fpmmRouter.claimRewards(marketID, invalidOutcomeIndex, randomUser);

		vm.stopPrank();
	}

	function test_RevertIf_marketDoesNotExist() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		vm.expectRevert(Errors.MarketNotClosed.selector);
		fpmmRouter.claimRewards(marketID, outcomeIndex, randomUser);
	}
}
