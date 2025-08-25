// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import {FPMMRouter} from "../../src/FPMMRouter.sol";
import {IFPMMRouter} from "../../src/interfaces/IFPMMRouter.sol";
import {IRewarder} from "../../src/interfaces/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/IConditionalTokens.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/IFixedProductMarketMaker.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

contract SellOutcomeTokensTest is Test {
	FPMMRouter fpmmRouter;
	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);
	IConditionalTokens conditionalTokens =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);

	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;

	uint256 returnAmount = 10000000;
	uint256 outcomeIndex = 1;
	uint256 maxOutcomeTokensToSell = 25000000; // Increased from 11 to allow for slippage

	address buyer = address(0x1234567890123456789012345678901234567890);

	function setUp() public {
		vm.createSelectFork(DevConfig.RPC_URL);

		vm.startPrank(owner);
		FPMMRouter impl = new FPMMRouter();

		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);

		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));

		rewarder.setRouterAddress(address(fpmmRouter));
		rewarder.setConditionalTokens(address(conditionalTokens));
		rewarder.addToWhitelist(address(fpmmRouter));
		rewarder.addToWhitelist(owner);
		vm.stopPrank();

		vm.prank(address(rewarder));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		vm.prank(address(rewarder));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(conditionalTokens),
			true
		);

		deal(
			collateralToken,
			address(fpmmRouter),
			1000000000000000000 * 10 ** 6
		); // 1,000,000
	}

	function test_sellOutcomeTokens_Success() public {
		deal(collateralToken, buyer, 1000000000000000000);

		vm.startPrank(buyer);

		IERC20(collateralToken).approve(address(rewarder), 1000000000000000000);
		rewarder.deposit(1000000000000000000);

		vm.stopPrank();

		uint256 marketId = _createMarket();
		_buyOutcomeTokens(marketId);
		address marketAddress = fpmmRouter.getMarketAddress(marketId);

		uint256[] memory poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceBefore = poolBalances[outcomeIndex];

		uint256[10] memory usersOutcomeTokensAmount = rewarder
			.getUserMarketOutcomeTokens(buyer, marketId);

		vm.prank(owner);
		uint256 tokenSold = fpmmRouter.sellOutcomeTokens(
			marketId,
			usersOutcomeTokensAmount[outcomeIndex],
			outcomeIndex,
			1,
			buyer
		);

		uint256[10] memory usersOutcomeTokensAmountAfter = rewarder
			.getUserMarketOutcomeTokens(buyer, marketId);

		poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceAfter = poolBalances[outcomeIndex];

		console.log("tokenSold", tokenSold);
		console.log("balanceAfter", balanceAfter);
		console.log("balanceBefore", balanceBefore);
		console.log(
			"usersOutcomeTokensAmountBefore",
			usersOutcomeTokensAmount[outcomeIndex]
		);
		console.log(
			"usersOutcomeTokensAmountAfter",
			usersOutcomeTokensAmountAfter[outcomeIndex]
		);

		assertTrue(tokenSold > 0);
		assertTrue(balanceAfter > balanceBefore); // Pool balance should increase when we sell to it
	}

	function test_sellOutcomeTokens_RevertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 999;

		vm.expectRevert(IFPMMRouter.MarketDoesNotExist.selector);
		fpmmRouter.sellOutcomeTokens(
			invalidMarketId,
			returnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell,
			buyer
		);
	}

	function test_sellOutcomeTokens_RevertIf_ZeroAmount() public {
		uint256 marketId = _createMarket();

		uint256 invalidReturnAmount = 0;
		vm.startPrank(owner);
		vm.expectRevert(IFPMMRouter.ZeroAmount.selector);
		fpmmRouter.sellOutcomeTokens(
			marketId,
			invalidReturnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell,
			buyer
		);
	}

	function test_sellOutcomeTokens_RevertIf_MarketClosed() public {
		uint256 marketId = _createMarket();
		_buyOutcomeTokens(marketId);

		// Resolve the market to close it
		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1; // Outcome 0 wins
		payouts[1] = 0; // Outcome 1 loses

		vm.prank(address(fpmmRouter));
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionId,
			payouts
		);

		vm.expectRevert(IFPMMRouter.MarketAlreadyClosed.selector);
		vm.prank(owner);
		fpmmRouter.sellOutcomeTokens(
			marketId,
			returnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell,
			buyer
		);
	}

	function _createMarket() internal returns (uint256 marketId) {
		uint256 fee = 0;
		uint256 investmentAmount = 1000000000000000000;
		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
		uint256 outComeSlots = 2;

		vm.startPrank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		marketId = fpmmRouter.createMarket(
			collateralToken,
			investmentAmount,
			fee,
			questionId,
			outComeSlots
		);

		return marketId;
	}

	function _addLiquidity(
		uint256 marketId,
		address provider
	) internal returns (uint256 sharesMinted) {
		uint256 fundingAmount = 1000000000000000000;
		uint256[] memory distributionHint = new uint256[](0);

		// distributionHint[0] = 0;
		// distributionHint[1] = 0;

		vm.startPrank(provider);

		deal(collateralToken, provider, 1000000000000000000 * 10 ** 6); // 1,000,000 USDC
		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

		sharesMinted = fpmmRouter.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint,
			collateralToken
		);

		vm.stopPrank();
	}

	function _buyOutcomeTokens(
		uint256 marketId
	) internal returns (uint256 tokensBought) {
		uint256 investmentAmount = 100000000;
		uint256 minOutcomeTokensToBuy = 1;

		deal(collateralToken, buyer, investmentAmount);

		vm.startPrank(buyer);

		IERC20(collateralToken).approve(address(rewarder), investmentAmount);
		rewarder.deposit(investmentAmount);

		vm.stopPrank();

		_addLiquidity(marketId, owner);

		deal(collateralToken, fpmmRouter.REWARDER(), investmentAmount);

		vm.prank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		// Give approval from REWARDER to fpmmRouter for selling tokens
		vm.prank(fpmmRouter.REWARDER());
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		vm.prank(owner);
		tokensBought = fpmmRouter.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}
}
