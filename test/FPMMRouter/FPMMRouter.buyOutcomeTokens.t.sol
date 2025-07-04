// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import "../../src/FPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract BuyOutcomeTokensTest is Test {
	FPMMRouter fpmmRouter;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;

	uint256 investmentAmount = 10000000000000000000000000000;
	uint256 outcomeIndex = 1;
	uint256 minOutcomeTokensToBuy = 1;

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		vm.prank(owner);

		FPMMRouter impl = new FPMMRouter();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));

		console.log("fpmmRouter.REWARDER: ", fpmmRouter.REWARDER());
		console.log("fpmmRouter.REWARDER: ", fpmmRouter.REWARDER());
		console.log("fpmmRouter.REWARDER: ", fpmmRouter.REWARDER());
		console.log("fpmmRouter.REWARDER: ", fpmmRouter.REWARDER());
	}

	function test_buyOutcomeTokens() public {
		uint256 marketId = createMarket("Will lalala lalale?");
		uint256 sharesMinted = addLiquidity(marketId, owner);

		console.log("Shares minted:", sharesMinted);
		console.log("Market ID:", marketId);

		// Fund user with collateral tokens
		deal(collateralToken, owner, investmentAmount);

		vm.startPrank(owner);
		// Approve tokens for helper
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		uint256 tokensBought = fpmmRouter.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
		vm.stopPrank();

		// Verify tokens were bought
		assertGt(tokensBought, 0, "Should receive outcome tokens");
		console.log("Tokens bought:", tokensBought);
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.expectRevert(IFPMMRouter.MarketDoesNotExist.selector);
		fpmmRouter.buyOutcomeTokens(
			invalidMarketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
	}

	function test_revertIf_investmentZeroAmount() public {
		uint256 marketId = createMarket("Will test testing test");

		uint256 invalidInvestmentAmount = 0;

		vm.expectRevert(IFPMMRouter.ZeroAmount.selector);
		fpmmRouter.buyOutcomeTokens(
			marketId,
			invalidInvestmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
	}

	function test_revertIf_MarketClosed() public {
		uint256 marketId = createMarket("Will closed market test pass?");
		addLiquidity(marketId, owner);

		// Resolve the market to close it
		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), "Will closed market test pass?")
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

		// Try to buy tokens on closed market
		deal(collateralToken, owner, investmentAmount);
		vm.prank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		vm.expectRevert(IFPMMRouter.MarketClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
	}

	function createMarket(
		string memory question
	) public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), question)
		);
		uint256 outComeSlots = 2;
		address oracle = owner;

		console.log("Creating market");
		vm.prank(owner);
		marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		console.log("Market created");

		return marketId;
	}

	function addLiquidity(
		uint256 marketId,
		address provider
	) public returns (uint256 sharesMinted) {
		uint256 fundingAmount = 1000000000000000000;
		uint256[] memory distributionHint = new uint256[](2);

		distributionHint[0] = 50;
		distributionHint[1] = 50;

		// Fund the provider (user), not the helper contract
		deal(collateralToken, provider, fundingAmount);

		vm.startPrank(provider);
		// Approve FPMMRouter to spend tokens
		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

		sharesMinted = fpmmRouter.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint,
			collateralToken
		);
		vm.stopPrank();
	}
}
