// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.27;

import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {RouterHarnessSetUp} from "test/FPMMRouterV2/RouterHarnessSetUp.sol";

contract CalcCollateralForLPSharesTest is RouterHarnessSetUp {
	function test_calcCollateralForLPShares() public {
		(uint256 marketID, ) = _createMarket(0);
		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

		uint256 collateral = routerHarness.calcCollateralForLPShares(marketID, sharesMinted);

		assertEq(collateral, sharesMinted);
	}

	function test_calcCollateralForLPShares_partialShares() public {
		(uint256 marketID, ) = _createMarket(0);
		uint256 sharesMinted = _addLiquidity(marketID, OWNER);

		uint256 halfShares = sharesMinted / 2;
		uint256 collateral = routerHarness.calcCollateralForLPShares(marketID, halfShares);

		assertApproxEqRel(collateral, halfShares, 0.01e18);
	}

	function test_calcCollateralForLPShares_zeroTotalSupply() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(0);

		assertEq(fpmm.totalSupply(), 0);

		uint256 collateral = routerHarness.calcCollateralForLPShares(marketID, 1e18);
		assertEq(collateral, 0);
	}

	function test_RevertIf_marketDoesNotExist() public {
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		routerHarness.calcCollateralForLPShares(invalidMarketID, 1e18);
	}

	function test_calcCollateralForLPShares_zeroShares() public {
		(uint256 marketID, ) = _createMarket(0);
		_addLiquidity(marketID, OWNER);

		uint256 collateral = routerHarness.calcCollateralForLPShares(marketID, 0);
		assertEq(collateral, 0);
	}
}
