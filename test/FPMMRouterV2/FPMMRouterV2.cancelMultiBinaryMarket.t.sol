// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";

contract CancelMultiBinaryMarketTest is RouterSetUp {
	function test_cancelMultiBinaryMarket() public {
		vm.startPrank(OWNER);
		uint256[] memory marketIDs = fpmmRouter.createMultiBinaryMarket(
			COLLATERAL_TOKEN,
			fundingAmount,
			fee,
			2,
			""
		);

		fpmmRouter.cancelMultiBinaryMarket(marketIDs);
		vm.stopPrank();

		assertTrue(fpmmRouter.markets(marketIDs[0]).isClosed);
		assertTrue(fpmmRouter.markets(marketIDs[1]).isClosed);
	}
}
