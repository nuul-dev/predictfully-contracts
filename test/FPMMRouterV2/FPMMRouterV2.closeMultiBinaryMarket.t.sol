// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {Structs} from "../../src/interfaces/Structs.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";

import {console} from "forge-std/console.sol";

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";

contract CloseMultiBinaryMarketTest is TestHelper {
	function test_closeMultiBinaryMarket() public {
		uint256[] memory marketIDs = _createMarkets();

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
			1000000000000000000,
			1,
			1,
			owner
		);

		fpmmRouter.closeMultiBinaryMarket(marketsToClose);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketIDs[0],
			1000000000000000000,
			1,
			1,
			owner
		);
		vm.stopPrank();
	}

	function _createMarkets() internal returns (uint256[] memory marketIDs) {
		uint256 collateralAmount = 1000000000000000000;
		deal(collateralToken, owner, collateralAmount);
		vm.startPrank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), collateralAmount);

		marketIDs = fpmmRouter.createMultiBinaryMarket(
			collateralToken,
			collateralAmount / 2,
			fee,
			questionIDs
		);
		vm.stopPrank();
	}
}
