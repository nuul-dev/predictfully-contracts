 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

// import {
// 	OwnableUpgradeable
// } from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";

// contract WithdrawMarketFeesTest is TestHelper {
// 	function test_withdrawMarketFees() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		_generateFee(marketID);

// 		vm.prank(owner);
// 		uint256 feeAmount = fpmmRouter.withdrawMarketFees(marketID);

// 		assertGt(feeAmount, 0);
// 	}

// 	function test_revertIf_marketDoesNotExist() public {
// 		vm.prank(owner);
// 		vm.expectRevert(Errors.MarketDoesNotExist.selector);
// 		fpmmRouter.withdrawMarketFees(invalidMarketID);
// 	}

// 	function test_RevertIf_notOwner() public {
// 		vm.startPrank(randomUser);

// 		vm.expectRevert(
// 			abi.encodeWithSelector(
// 				OwnableUpgradeable.OwnableUnauthorizedAccount.selector,
// 				randomUser
// 			)
// 		);
// 		fpmmRouter.withdrawMarketFees(invalidMarketID);

// 		vm.stopPrank();
// 	}

// 	function _generateFee(uint256 marketID) internal {
// 		_depositInVault(randomUser, fundingAmount * 3);

// 		vm.prank(owner);
// 		fpmmRouter.buyShares(
// 			marketID,
// 			fundingAmount / 2,
// 			outcomeIndex,
// 			minSharesToBuy,
// 			randomUser
// 		);

// 		uint256[32] memory usersShares = vault.getUserMarketShares(
// 			randomUser,
// 			marketID
// 		);

// 		vm.prank(owner);
// 		fpmmRouter.sellShares(
// 			marketID,
// 			usersShares[outcomeIndex] / 2,
// 			outcomeIndex,
// 			minSharesToBuy,
// 			randomUser
// 		);

// 		vm.prank(owner);
// 		fpmmRouter.buyShares(
// 			marketID,
// 			fundingAmount / 2,
// 			outcomeIndex,
// 			minSharesToBuy,
// 			randomUser
// 		);
// 	}
// }
