// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.27;

import {RouterSetUp} from "test/FpmmRouterV2/RouterSetUp.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IRouterErrors as Errors} from "src/interfaces/Router/IRouterErrors.sol";
import {Base} from "src/Base.sol";

contract AddLiquidityTest is RouterSetUp {
	function test_addLiquidity_LPTokensGoToProvider() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(0);

		address provider = makeAddr("provider");

		uint256 providerLPBalanceBefore = fpmm.balanceOf(provider);
		uint256 contractLPBalanceBefore = fpmm.balanceOf(address(fpmmRouter));

		uint256 sharesMinted = _addLiquidity(marketID, provider);

		uint256 providerLPBalanceAfter = fpmm.balanceOf(provider);
		uint256 contractLPBalanceAfter = fpmm.balanceOf(address(fpmmRouter));

		assertEq(sharesMinted, fundingAmount, "Shares minted should equal funding amount");
		assertEq(
			providerLPBalanceAfter,
			providerLPBalanceBefore + sharesMinted,
			"Provider should receive LP tokens"
		);
		assertEq(
			contractLPBalanceAfter,
			contractLPBalanceBefore,
			"Contract should not hold LP tokens"
		);
	}

	function test_RevertIf_fundingZeroAmount() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		uint256[] memory distributionHint = _getDistributionHint(false);

		vm.prank(OWNER);
		vm.expectRevert(Base.ZeroAmount.selector);
		fpmmRouter.addLiquidity(marketID, zeroAmount, distributionHint, COLLATERAL_TOKEN);
	}

	function test_RevertIf_invalidDistributionHintLength() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		uint256[] memory invalidDistributionHint = _getDistributionHint(true);

		vm.expectRevert(Errors.InvalidDistributionHintLength.selector);
		fpmmRouter.addLiquidity(marketID, fundingAmount, invalidDistributionHint, COLLATERAL_TOKEN);
	}

	function test_RevertIf_marketClose() public {
		(uint256 marketID, ) = _createMarket(fundingAmount);

		uint256[] memory distributionHint = _getDistributionHint(false);

		vm.prank(OWNER);
		fpmmRouter.closeMarket(optionID, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.addLiquidity(marketID, fundingAmount, distributionHint, COLLATERAL_TOKEN);
	}

	// function test_RevertIf_marketDoesNotExist() public {
	// 	uint256[] memory distributionHint = _getDistributionHint(false);

	// 	vm.expectRevert(Errors.MarketDoesNotExist.selector);
	// 	fpmmRouter.addLiquidity(invalidMarketID, fundingAmount, distributionHint, COLLATERAL_TOKEN);
	// }
}
