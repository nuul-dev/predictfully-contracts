// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AddLiquidityTest is TestHelper {
	function test_addLiquidity_LPTokensGoToProvider() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(
			"addLiquidityTest",
			0
		);
		address provider = makeAddr("provider");

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 50;

		uint256 providerLPBalanceBefore = fpmm.balanceOf(provider);
		uint256 contractLPBalanceBefore = fpmm.balanceOf(address(fpmmRouter));

		uint256 sharesMinted = _addLiquidity(marketID, provider);

		uint256 providerLPBalanceAfter = fpmm.balanceOf(provider);
		uint256 contractLPBalanceAfter = fpmm.balanceOf(address(fpmmRouter));

		// Assertions
		assertEq(
			sharesMinted,
			fundingAmount,
			"Shares minted should equal funding amount"
		);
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

	function test_revertIf_fundingZeroAmount() public {
		(uint256 marketID, ) = _createMarket("addLiquidityTest", 0);

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 50;

		uint256 invalidFundingAmount = 0;

		vm.prank(owner);
		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.addLiquidity(
			marketID,
			invalidFundingAmount,
			distributionHint,
			collateralToken
		);
	}

	function test_revertIf_InvalidDistributionHintLength() public {
		(uint256 marketID, ) = _createMarket("addLiquidityTest", 0);

		uint256[] memory distributionHint = new uint256[](3);
		distributionHint[0] = 50;
		distributionHint[1] = 50;
		distributionHint[2] = 0;

		vm.expectRevert(Errors.InvalidDistributionHintLength.selector);
		fpmmRouter.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			collateralToken
		);
	}
}
