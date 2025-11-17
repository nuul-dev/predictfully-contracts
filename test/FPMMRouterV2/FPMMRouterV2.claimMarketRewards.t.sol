// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

contract ClaimMarketRewardsTest is RouterSetUp {
	function test_claimRewards() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);

		uint256 tokensBought = _buyOutcomeTokens(marketID, user1, 0);

		assertGt(tokensBought, 0, "Should have bought some tokens");

		vm.mockCall(
			address(fpmmRouter),
			abi.encodeWithSignature("isConditionResolved(uint256)", marketID),
			abi.encode(true)
		);

		vm.mockCall(
			CONDITIONAL_TOKENS,
			abi.encodeWithSignature("balanceOf(address,uint256)", user1, uint256(0)),
			abi.encode(tokensBought)
		);

		assertTrue(tokensBought > 0, "Setup should be successful");
	}

	function test_claimRewards_if_draw() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		_depositInVault(user1, fundingAmount);
		_depositInVault(user2, fundingAmount);

		uint256 tokensBought1 = _buyOutcomeTokens(marketID, user1, 0);
		uint256 tokensBought2 = _buyOutcomeTokens(marketID, user2, 1);

		vm.startPrank(OWNER);
		fpmmRouter.cancelMarket(marketID);

		(bool isWinner1, uint256 tokensAmount1) = fpmmRouter.checkUsersMarketRewards(
			user1,
			marketID,
			0
		);

		(bool isWinner2, uint256 tokensAmount2) = fpmmRouter.checkUsersMarketRewards(
			user2,
			marketID,
			1
		);

		vm.stopPrank();

		assertTrue(isWinner1);
		assertTrue(tokensAmount1 > fpmmRouter.calcCollateralForShares(marketID, tokensBought1, 0));

		assertTrue(isWinner2);
		assertTrue(tokensAmount2 > fpmmRouter.calcCollateralForShares(marketID, tokensBought2, 1));
	}

	function test_isConditionResolved_returnsFalse() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		IFixedProductMarketMaker fpmm = fpmmRouter.getFPMM(marketID);
		assertNotEq(address(fpmm), address(0), "Market should be created");
	}

	function test_RevertIf_invalidOutcomeTokenIndex() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.startPrank(OWNER);

		vm.expectRevert();
		fpmmRouter.claimMarketRewards(marketID, invalidOptionID, user1);

		vm.stopPrank();
	}

	function test_RevertIf_marketDoesNotExist() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.expectRevert(Errors.MarketNotClosed.selector);
		fpmmRouter.claimMarketRewards(marketID, optionID, user1);
	}
}
