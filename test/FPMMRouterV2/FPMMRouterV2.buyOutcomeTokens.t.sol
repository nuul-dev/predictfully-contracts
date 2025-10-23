// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Errors} from "../../src/interfaces/Errors.sol";

contract BuyOutcomeTokensTest is TestHelper {
	function test_buyOutcomeTokens() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		deal(collateralToken, randomUser, fundingAmount * 2);
		_depositInRewarder(randomUser, fundingAmount);

		vm.prank(owner);
		uint256 tokensBought = fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		assertGt(tokensBought, 0, "Should receive outcome tokens");

		uint256[10] memory userBalanceOnRewarder = rewarder
			.getUserMarketOutcomeTokens(randomUser, marketID);
		assertEq(
			userBalanceOnRewarder[outcomeIndex],
			tokensBought,
			"Rewarder should have received outcome tokens"
		);
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketID = 12;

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

	function test_revertIf_investmentZeroAmount() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256 invalidfundingAmount = 0;
		vm.startPrank(owner);

		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.buyOutcomeTokens(
			marketID,
			invalidfundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);
	}

	function test_revertIf_MarketClosed() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);
		vm.startPrank(owner);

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
}
