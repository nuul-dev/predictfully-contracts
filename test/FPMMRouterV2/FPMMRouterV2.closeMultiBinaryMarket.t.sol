 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {ClosingMarketData} from "src/libraries/Storages/MarketsStorage.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// import {TestHelper} from "test/FpmmRouterV2/_TestHelper.sol";

// contract CloseMultiBinaryMarketTest is TestHelper {
// 	function test_closeMultiBinaryMarket() public {
// 		uint256[] memory marketIDs = _createMarkets();
// 		outcomeIndex = 1;

// 		_depositInVault(randomUser, fundingAmount);

// 		vm.startPrank(owner);
// 		ClosingMarketData[] memory marketsToClose = new ClosingMarketData[](marketIDs.length);
// 		for (uint256 i = 0; i < marketIDs.length; i++) {
// 			marketsToClose[i] = ClosingMarketData({
// 				outcomeIndexToPayout: 0,
// 				marketID: marketIDs[i]
// 			});
// 		}

// 		fpmmRouter.buyShares(marketIDs[0], fundingAmount, outcomeIndex, minSharesToBuy, randomUser);

// 		fpmmRouter.closeMultiBinaryMarket(marketsToClose);

// 		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
// 		fpmmRouter.buyShares(marketIDs[0], fundingAmount, outcomeIndex, minSharesToBuy, randomUser);

// 		vm.stopPrank();
// 	}

// 	function _createMarkets() internal returns (uint256[] memory marketIDs) {
// 		deal(collateralToken, owner, fundingAmount);

// 		vm.startPrank(owner);

// 		IERC20(collateralToken).approve(address(fpmmRouter), type(uint256).max);

// 		marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			collateralToken,
// 			fundingAmount / 2,
// 			fee,
// 			questionIDs
// 		);

// 		vm.stopPrank();
// 	}
// }
