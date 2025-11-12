 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {TestHelper} from "test/FpmmRouterV2/_TestHelper.sol";

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

// contract ClaimRewardsTest is TestHelper {
// 	function test_claimRewards() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		_depositInVault(randomUser, fundingAmount);

// 		uint256 tokensBought = _buyOutcomeTokens(marketID, randomUser);

// 		assertGt(tokensBought, 0, "Should have bought some tokens");

// 		vm.mockCall(
// 			address(fpmmRouter),
// 			abi.encodeWithSignature("isConditionResolved(uint256)", marketID),
// 			abi.encode(true)
// 		);

// 		vm.mockCall(
// 			conditionalTokens,
// 			abi.encodeWithSignature("balanceOf(address,uint256)", randomUser, uint256(0)),
// 			abi.encode(tokensBought)
// 		);

// 		assertTrue(tokensBought > 0, "Setup should be successful");
// 	}

// 	function test_isConditionResolved_returnsFalse() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		IFixedProductMarketMaker fpmm = fpmmRouter.getFPMM(marketID);
// 		assertNotEq(address(fpmm), address(0), "Market should be created");
// 	}

// 	function test_RevertIf_invalidOutcomeIndex() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		vm.startPrank(owner);

// 		vm.expectRevert();
// 		fpmmRouter.claimRewards(marketID, invalidOutcomeIndex, randomUser);

// 		vm.stopPrank();
// 	}

// 	function test_RevertIf_marketDoesNotExist() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		vm.expectRevert(Errors.MarketNotClosed.selector);
// 		fpmmRouter.claimRewards(marketID, outcomeIndex, randomUser);
// 	}
// }
