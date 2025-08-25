// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import {FPMMRouter} from "../../src/FPMMRouter.sol";
import {IFPMMRouter} from "../../src/interfaces/IFPMMRouter.sol";
import {IRewarder} from "../../src/interfaces/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/IConditionalTokens.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC1155} from "openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

contract BuyOutcomeTokensTest is Test {
	FPMMRouter fpmmRouter;
	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);

	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;

	uint256 investmentAmount = 10000000000000000000000000000;
	uint256 outcomeIndex = 1;
	uint256 minOutcomeTokensToBuy = 1;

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

	function test_buyOutcomeTokens() public {
		uint256 marketId = _createMarket("Will lalala lalale?");
		_addLiquidity(marketId, owner);

		deal(collateralToken, buyer, investmentAmount * 2);

		vm.startPrank(buyer);
		IERC20(collateralToken).approve(
			address(rewarder),
			investmentAmount * 2
		);
		rewarder.deposit(investmentAmount);
		vm.stopPrank();

		vm.prank(fpmmRouter.REWARDER());
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		vm.prank(owner);
		uint256 tokensBought = fpmmRouter.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);

		uint256[10] memory usersOutcomeTokensAmount = rewarder
			.getUserMarketOutcomeTokens(buyer, marketId);

		console.log("tokensBought", tokensBought);
		console.log("usersOutcomeTokensAmount[0]", usersOutcomeTokensAmount[0]);
		console.log("usersOutcomeTokensAmount[1]", usersOutcomeTokensAmount[1]);

		assertGt(tokensBought, 0, "Should receive outcome tokens");

		// Verify outcome tokens were transferred to rewarder
		uint256 positionId = fpmmRouter.marketPositionIds(
			marketId,
			outcomeIndex
		);
		uint256 rewarderBalance = IERC1155(conditionalTokens).balanceOf(
			fpmmRouter.REWARDER(),
			positionId
		);
		assertEq(
			rewarderBalance,
			tokensBought,
			"Rewarder should have received outcome tokens"
		);
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.expectRevert(IFPMMRouter.MarketDoesNotExist.selector);
		fpmmRouter.buyOutcomeTokens(
			invalidMarketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}

	function test_revertIf_investmentZeroAmount() public {
		uint256 marketId = _createMarket("Will test testing test");

		uint256 invalidInvestmentAmount = 0;

		vm.expectRevert(IFPMMRouter.ZeroAmount.selector);
		fpmmRouter.buyOutcomeTokens(
			marketId,
			invalidInvestmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}

	function test_revertIf_MarketClosed() public {
		uint256 marketId = _createMarket("Will closed market test pass?");
		_addLiquidity(marketId, owner);

		// Resolve the market to close it
		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), "Will closed market test pass?")
		);
		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1; // Outcome 0 wins
		payouts[1] = 0; // Outcome 1 loses

		vm.prank(address(fpmmRouter));
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionId,
			payouts
		);

		// Try to buy tokens on closed market
		deal(collateralToken, owner, investmentAmount);
		vm.prank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		vm.expectRevert(IFPMMRouter.MarketAlreadyClosed.selector);
		fpmmRouter.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}

	function _createMarket(
		string memory question
	) internal returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), question)
		);
		uint256 outComeSlots = 2;

		vm.prank(owner);
		marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionId,
			outComeSlots
		);

		console.log("Market created");

		return marketId;
	}

	function _addLiquidity(
		uint256 marketId,
		address provider
	) internal returns (uint256 sharesMinted) {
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
