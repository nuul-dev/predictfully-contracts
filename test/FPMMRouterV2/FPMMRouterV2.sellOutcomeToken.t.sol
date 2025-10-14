// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
import {IWhitelist} from "../../lib/helpers/src/interfaces/IWhitelist.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";
import {console} from "forge-std/console.sol";

contract SellOutcomeTokensTest is Test {
	FPMMRouterV2 fpmmRouter;
	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);
	IConditionalTokens conditionalTokens =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);
	Whitelist whitelist;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;

	uint256 outcomeTokensToSell = 10000000;
	uint256 outcomeIndex = 1;
	uint256 minReturnAmount = 1; // Increased from 11 to allow for slippage

	address buyer = address(0x1234567890123456789012345678901234567890);

	function setUp() public {
		vm.createSelectFork(DevConfig.RPC_URL);

		vm.startPrank(owner);
		whitelist = new Whitelist();

		FPMMRouterV2 impl = new FPMMRouterV2(
			DevConfig.FACTORY,
			DevConfig.CONDITIONAL_TOKENS,
			DevConfig.POINTS_ADDRESS
		);

		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner,
			0x0008496E2f6862e4fA69805BfC2a27D267dfeB23
		);

		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);

		fpmmRouter = FPMMRouterV2(address(proxy));

		fpmmRouter.setWhitelistContract(
			0x0008496E2f6862e4fA69805BfC2a27D267dfeB23
		);
		fpmmRouter.setRewarder(address(rewarder));

		rewarder.setRouterAddress(address(fpmmRouter));
		rewarder.setConditionalTokens(address(conditionalTokens));
		rewarder.addToWhitelist(address(fpmmRouter));
		rewarder.addToWhitelist(owner);

		vm.stopPrank();
		vm.startPrank(address(rewarder));

		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(conditionalTokens),
			true
		);

		deal(
			collateralToken,
			address(fpmmRouter),
			1000000000000000000 * 10 ** 6
		);
		vm.stopPrank();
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
		vm.startPrank(owner);
		vm.expectRevert(Errors.MarketDoesNotExist.selector);
		fpmmRouter.sellOutcomeTokens(
			invalidMarketId,
			outcomeTokensToSell,
			outcomeIndex,
			minReturnAmount,
			buyer
		);
	}

	function test_sellOutcomeTokens_RevertIf_ZeroAmount() public {
		uint256 marketId = _createMarket();

		uint256 invalidOutcomeTokensToSell = 0;
		vm.startPrank(owner);
		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.sellOutcomeTokens(
			marketId,
			invalidOutcomeTokensToSell,
			outcomeIndex,
			minReturnAmount,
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
		vm.startPrank(owner);
		fpmmRouter.closeMarket(questionId, 0, marketId);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.sellOutcomeTokens(
			marketId,
			outcomeTokensToSell,
			outcomeIndex,
			minReturnAmount,
			buyer
		);
	}

	function test_sellOutcomeTokens_reverts_if_not_in_whitelist() public {
		uint256 marketId = _createMarket();
		_buyOutcomeTokens(marketId);

		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		fpmmRouter.sellOutcomeTokens(
			marketId,
			outcomeTokensToSell,
			outcomeIndex,
			minReturnAmount,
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

		deal(collateralToken, address(rewarder), investmentAmount);

		vm.prank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		// Give approval from REWARDER to fpmmRouter for selling tokens
		vm.prank(address(rewarder));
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
