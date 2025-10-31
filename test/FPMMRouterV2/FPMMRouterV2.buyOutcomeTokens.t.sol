// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Errors} from "../../src/interfaces/Errors.sol";

contract BuyOutcomeTokensTest is TestHelper {
	function test_buyOutcomeTokens() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_depositInRewarder(randomUser, fundingAmount);

		vm.prank(owner);
		uint256 tokensBought = fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		uint256[10] memory userBalanceOnRewarder = rewarder
			.getUserMarketOutcomeTokens(randomUser, marketID);

		assertGt(tokensBought, 0, "Should receive outcome tokens");
		assertEq(
			userBalanceOnRewarder[outcomeIndex],
			tokensBought,
			"Rewarder should have received outcome tokens"
		);
	}

	function test_RevertIf_marketDoesNotExist() public {
		vm.startPrank(owner);

		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.buyOutcomeTokens(
			invalidMarketID,
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_investmentZeroAmount() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		vm.startPrank(owner);

		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.buyOutcomeTokens(
			marketID,
			zeroAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_marketClosed() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		vm.prank(owner);
		fpmmRouter.closeMarket(
			keccak256(abi.encodePacked(address(owner), question)),
			0,
			marketID
		);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_RevertIf_invalidOutcomeIndex() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256 invalidOutcomeIndex = 999;

		vm.startPrank(owner);
		vm.expectRevert(Errors.InvalidOutcomeIndex.selector);
		fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount,
			invalidOutcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}
}
