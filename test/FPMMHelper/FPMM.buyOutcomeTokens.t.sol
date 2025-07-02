// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract BuyOutcomeTokensTest is Test {
	FPMMHelper fpmmHelper;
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
		FPMMHelper impl = new FPMMHelper();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmHelper = FPMMHelper(address(proxy));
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
		IERC20(collateralToken).approve(address(fpmmHelper), investmentAmount);

		uint256 tokensBought = fpmmHelper.buyOutcomeTokens(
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

		vm.expectRevert(IFPMMHelper.MarketDoesNotExist.selector);
		fpmmHelper.buyOutcomeTokens(
			invalidMarketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
	}

	function test_revertIf_investmentZeroAmount() public {
		uint256 marketId = createMarket("Will test testing test");

		uint256 invalidInvestmentAmount = 0;

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fpmmHelper.buyOutcomeTokens(
			marketId,
			invalidInvestmentAmount,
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
		marketId = fpmmHelper.createMarket(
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
		// Approve FPMMHelper to spend tokens
		IERC20(collateralToken).approve(address(fpmmHelper), fundingAmount);

		sharesMinted = fpmmHelper.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint,
			collateralToken
		);
		vm.stopPrank();
	}
}
