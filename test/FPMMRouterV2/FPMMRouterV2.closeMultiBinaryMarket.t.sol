// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Errors} from "../../src/interfaces/Errors.sol";
import {Structs} from "../../src/interfaces/Structs.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

contract CloseMultiBinaryMarketTest is TestHelper {
	function test_closeMultiBinaryMarket() public {
		uint256[] memory marketIDs = _createMarkets();
		outcomeIndex = 1;

		_depositInVault(randomUser, fundingAmount);

		vm.startPrank(owner);
		Structs.ClosingMarketData[]
			memory marketsToClose = new Structs.ClosingMarketData[](
				marketIDs.length
			);
		for (uint256 i = 0; i < marketIDs.length; i++) {
			marketsToClose[i] = Structs.ClosingMarketData({
				questionID: questionIDs[i],
				outcomeIndexToPayout: 0,
				marketID: marketIDs[i]
			});
		}

		fpmmRouter.buyOutcomeTokens(
			marketIDs[0],
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		fpmmRouter.closeMultiBinaryMarket(marketsToClose);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketIDs[0],
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			randomUser
		);

		vm.stopPrank();
	}

	function _createMarkets() internal returns (uint256[] memory marketIDs) {
		deal(collateralToken, owner, fundingAmount);

		vm.startPrank(owner);

		IERC20(collateralToken).approve(address(fpmmRouter), type(uint256).max);

		marketIDs = fpmmRouter.createMultiBinaryMarket(
			collateralToken,
			fundingAmount / 2,
			fee,
			questionIDs
		);

		vm.stopPrank();
	}
}
