// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

contract CancelMarketTest is RouterSetUp {
	function test_cancelMarket() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		vm.startPrank(OWNER);
		fpmmRouter.cancelMarket(marketID);
		vm.stopPrank();

		assertTrue(fpmmRouter.markets(marketID).isClosed);
	}

	function test_RevertIf_marketDoesNotExist() public {
		vm.startPrank(OWNER);
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.cancelMarket(invalidMarketID);
		vm.stopPrank();
	}
}
