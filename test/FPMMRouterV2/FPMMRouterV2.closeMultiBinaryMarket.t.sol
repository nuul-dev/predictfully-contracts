 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
// import {ClosingMarketData} from "src/libraries/Storages/MarketsStorage.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";

// contract CloseMultiBinaryMarketTest is RouterSetUp {
// 	function test_closeMultiBinaryMarket() public {
// 		uint256[] memory marketIDs = _createMarkets();
// 		outcomeTokenIndex = 1;

// 		_depositInVault(randomUser, fundingAmount);

// 		vm.startPrank(OWNER);
// 		ClosingMarketData[] memory marketsToClose = new ClosingMarketData[](marketIDs.length);
// 		for (uint256 i = 0; i < marketIDs.length; i++) {
// 			marketsToClose[i] = ClosingMarketData({
// 				outcomeIndexToPayout: 0,
// 				marketID: marketIDs[i]
// 			});
// 		}

// 		fpmmRouter.buyOutcomeTokens(
// 			marketIDs[0],
// 			fundingAmount,
// 			outcomeTokenIndex,
// 			minOutcomeTokensToBuy,
// 			randomUser
// 		);

// 		fpmmRouter.closeMultiBinaryMarket(marketsToClose);

// 		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
// 		fpmmRouter.buyOutcomeTokens(
// 			marketIDs[0],
// 			fundingAmount,
// 			outcomeTokenIndex,
// 			minOutcomeTokensToBuy,
// 			randomUser
// 		);

// 		vm.stopPrank();
// 	}

// 	function _createMarkets() internal returns (uint256[] memory marketIDs) {
// 		deal(COLLATERAL_TOKEN, OWNER, fundingAmount);

// 		vm.startPrank(OWNER);

// 		IERC20(COLLATERAL_TOKEN).approve(address(fpmmRouter), type(uint256).max);

// 		marketIDs = fpmmRouter.createMultiBinaryMarket(
// 			COLLATERAL_TOKEN,
// 			fundingAmount / 2,
// 			fee,
// 			2,
// 			""
// 		);

// 		vm.stopPrank();
// 	}
// }
