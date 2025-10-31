// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
contract CloseMarketTest is TestHelper {
	function test_closeMarket() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		_buyOutcomeTokens(marketID, randomUser);
		_buyOutcomeTokens(marketID, randomUser1);

		uint256 userBalanceBefore = rewarder.balanceOf(randomUser);
		uint256 user1BalanceBefore = rewarder.balanceOf(randomUser1);

		console.log("userBalanceBefore", userBalanceBefore);
		console.log("user1BalanceBefore", user1BalanceBefore);

		bytes32 questionID = keccak256(
			abi.encodePacked(address(owner), question)
		);

		uint256[10] memory outcomeTokenBalances = rewarder
			.getUserMarketOutcomeTokens(randomUser, marketID);
		uint256[10] memory outcomeTokenBalances1 = rewarder
			.getUserMarketOutcomeTokens(randomUser1, marketID);

		console.log("outcomeTokenBalances[0]", outcomeTokenBalances[0]);
		console.log("outcomeTokenBalances[1]", outcomeTokenBalances[1]);
		console.log("outcomeTokenBalances1[0]", outcomeTokenBalances1[0]);
		console.log("outcomeTokenBalances1[1]", outcomeTokenBalances1[1]);

		vm.prank(owner);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);

		uint256 userBalanceAfter = rewarder.balanceOf(randomUser);
		uint256 user1BalanceAfter = rewarder.balanceOf(randomUser1);

		assertGt(userBalanceAfter, userBalanceBefore);
		assertGt(user1BalanceAfter, user1BalanceBefore);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);
	}

	// function test_closeMarket_reverts_if_not_in_whitelist() public {
	// 	uint256 marketID = _createMarket();
	// 	vm.prank(user0);
	// 	vm.expectRevert(IWhitelist.NotWhitelisted.selector);
	// 	fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);
	// }

	// function test_closeMarket_reverts_if_market_is_already_closed() public {
	// 	uint256 marketID = _createMarket();
	// 	vm.prank(owner);
	// 	fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);

	// 	vm.prank(owner);
	// 	vm.expectRevert(Errors.MarketAlreadyClosed.selector);
	// 	fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);
	// }

	// function _buyOutcomeTokens(
	// 	uint256 marketID,
	// 	address buyer
	// ) internal returns (uint256 tokensBought) {
	// 	uint256 investmentAmount = 100000000;
	// 	uint256 minOutcomeTokensToBuy = 1;

	// 	deal(collateralToken, buyer, investmentAmount);

	// 	vm.startPrank(buyer);

	// 	IERC20(collateralToken).approve(address(rewarder), investmentAmount);
	// 	rewarder.deposit(investmentAmount);

	// 	vm.stopPrank();

	// 	deal(collateralToken, address(rewarder), investmentAmount);

	// 	vm.prank(owner);
	// 	IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

	// 	vm.prank(address(rewarder));
	// 	IConditionalTokens(conditionalTokens).setApprovalForAll(
	// 		address(fpmmRouter),
	// 		true
	// 	);

	// 	vm.prank(owner);
	// 	tokensBought = fpmmRouter.buyOutcomeTokens(
	// 		marketID,
	// 		investmentAmount,
	// 		outcomeIndex,
	// 		minOutcomeTokensToBuy,
	// 		buyer
	// 	);
	// }
}
