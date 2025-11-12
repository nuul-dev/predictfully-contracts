 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {TestHelper} from "test/FpmmRouterV2/_TestHelper.sol";
// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {IVault} from "src/interfaces/Vault/IVault.sol";

// import {DevConfig} from "test/devConfig.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// import {Test} from "forge-std/Test.sol";
// import {console} from "forge-std/console.sol";

// contract CloseMarketTest is TestHelper {
// 	function test_closeMarket() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		_depositInVault(randomUser, fundingAmount);
// 		_depositInVault(randomUser1, fundingAmount);

// 		_buyOutcomeTokens(marketID, randomUser);
// 		_buyOutcomeTokens(marketID, randomUser1);

// 		uint256 userBalanceBefore = vault.balanceOf(randomUser, collateralToken);
// 		uint256 user1BalanceBefore = vault.balanceOf(randomUser1, collateralToken);

// 		bytes32 questionID = keccak256(abi.encodePacked(address(owner), question));

// 		vm.prank(owner);
// 		fpmmRouter.closeMarket(outcomeIndex, marketID);

// 		uint256 userBalanceAfter = vault.balanceOf(randomUser, collateralToken);
// 		uint256 user1BalanceAfter = vault.balanceOf(randomUser1, collateralToken);

// 		assertGt(userBalanceAfter, userBalanceBefore);
// 		assertGt(user1BalanceAfter, user1BalanceBefore);
// 	}

// 	function test_RevertIf_notWhitelisted() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);
// 		vm.prank(randomUser);
// 		vm.expectRevert(Errors.NotWhitelisted.selector);
// 		fpmmRouter.closeMarket(outcomeIndex, marketID);
// 	}

// 	function test_RevertIf_marketAlreadyClose() public {
// 		(uint256 marketID, ) = _createMarket(question, fundingAmount);

// 		bytes32 questionID = keccak256(abi.encodePacked(address(owner), question));

// 		vm.prank(owner);
// 		fpmmRouter.closeMarket(outcomeIndex, marketID);

// 		vm.prank(owner);
// 		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
// 		fpmmRouter.closeMarket(outcomeIndex, marketID);
// 	}
// }
