// SPDX-License-IDentifier: UNLICENSED

pragma solidity ^0.8.24;

import {TestHelper} from "../../test/FpmmRouterV2/_TestHelper.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AddLiquidityTest is TestHelper {
	function test_addLiquidity_LPTokensGoToProvider() public {
		(uint256 marketID, IFixedProductMarketMaker fpmm) = _createMarket(
			question,
			0
		);

		address provider = makeAddr("provider");

		uint256 providerLPBalanceBefore = fpmm.balanceOf(provider);
		uint256 contractLPBalanceBefore = fpmm.balanceOf(address(fpmmRouter));

		uint256 sharesMinted = _addLiquidity(marketID, provider);

		uint256 providerLPBalanceAfter = fpmm.balanceOf(provider);
		uint256 contractLPBalanceAfter = fpmm.balanceOf(address(fpmmRouter));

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

	function test_RevertIf_fundingZeroAmount() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256[] memory distributionHint = _getDistributionHint(false);

		vm.prank(owner);
		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.addLiquidity(
			marketID,
			zeroAmount,
			distributionHint,
			collateralToken
		);
	}

	function test_RevertIf_InvalidDistributionHintLength() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256[] memory distributionHint = _getDistributionHint(true);

		vm.expectRevert(Errors.InvalidDistributionHintLength.selector);
		fpmmRouter.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			collateralToken
		);
	}

	function test_RevertIf_marketClose() public {
		(uint256 marketID, ) = _createMarket(question, fundingAmount);

		uint256[] memory distributionHint = _getDistributionHint(false);

		bytes32 questionID = keccak256(
			abi.encodePacked(address(owner), question)
		);

		vm.prank(owner);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			collateralToken
		);
	}

	function test_RevertIf_marketDoesNotExist() public {
		uint256[] memory distributionHint = _getDistributionHint(false);

		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.addLiquidity(
			invalidMarketID,
			fundingAmount,
			distributionHint,
			collateralToken
		);
	}
}
