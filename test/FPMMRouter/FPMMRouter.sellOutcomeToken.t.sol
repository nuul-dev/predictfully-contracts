// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import "../../src/FPMMRouter.sol";
import "../../src/interfaces/IRewarder.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract SellOutcomeTokensTest is Test {
	FPMMRouter fpmmRouter;
	IRewarder rewarder = IRewarder(0x0A71f8667D67ca37f4617389ee407978e94971F0);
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
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startPrank(owner);

		fpmmRouter = FPMMRouter(DevConfig.ROUTER_PROXY);

		rewarder.addToWhitelist(address(fpmmRouter));

		deal(
			collateralToken,
			address(fpmmRouter),
			1000000000000000000 * 10 ** 6
		); // 1,000,000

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

		// uint256 marketPositionIds = fpmmRouter.marketPositionIds(marketId, 0);
		// uint256 marketPositionIds2 = fpmmRouter.marketPositionIds(marketId, 1);

		uint256[] memory poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceBefore = poolBalances[outcomeIndex];

		// Get the position ID to check rewarder balance
		// uint256[] memory positionIds = fpmmRouter.getPositionIds(marketId);
		uint256[2] memory usersOutcomeTokensAmount = rewarder
			.getUserMarketOutcomeTokens(buyer, marketId);

		// Calculate how much collateral we can get back by selling all tokens
		// uint256 outcomeTokensToSell = usersOutcomeTokensAmount / 2; // Sell half of tokens we have

		vm.prank(owner);
		uint256 tokenSold = fpmmRouter.sellOutcomeTokens(
			marketId,
			90000000, // Ask for a small fixed amount
			outcomeIndex,
			usersOutcomeTokensAmount[outcomeIndex], // Max tokens to sell = what we have
			buyer
		);

		poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceAfter = poolBalances[outcomeIndex];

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

		vm.prank(owner);
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionId,
			payouts
		);

		// Verify market is closed
		assertTrue(
			fpmmRouter.isMarketClosed(marketId),
			"Market should be closed"
		);

		// Try to sell tokens on closed market
		vm.expectRevert(IFPMMRouter.MarketClosed.selector);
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
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
		uint256 outComeSlots = 2;
		address oracle = owner;

		vm.prank(owner);
		marketId = fpmmRouter.createMarket(
			collateralToken,
			1000000000000000000,
			fee,
			oracle,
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
