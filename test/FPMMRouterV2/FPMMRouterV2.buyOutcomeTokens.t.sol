// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {IERC1155} from "openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";

import {Whitelist} from "lib/helpers/src/Whitelist.sol";
import {console} from "forge-std/console.sol";

contract BuyOutcomeTokensTest is Test {
	FPMMRouterV2 fpmmRouter;
	Whitelist whitelist;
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

		Whitelist whitelistImpl = new Whitelist();
		bytes memory whitelistData = abi.encodeWithSignature("initialize()");
		ERC1967Proxy whitelistProxy = new ERC1967Proxy(
			address(whitelistImpl),
			whitelistData
		);
		whitelist = Whitelist(address(whitelistProxy));

		FPMMRouterV2 impl = new FPMMRouterV2(
			DevConfig.FACTORY,
			DevConfig.CONDITIONAL_TOKENS,
			DevConfig.POINTS_ADDRESS
		);

		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner,
			address(whitelist),
			address(rewarder)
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

		vm.prank(address(rewarder));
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

		uint256[10] memory userBalanceOnRewarder = rewarder
			.getUserMarketOutcomeTokens(buyer, marketId);
		assertEq(
			userBalanceOnRewarder[outcomeIndex],
			tokensBought,
			"Rewarder should have received outcome tokens"
		);
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.startPrank(owner);

		vm.expectRevert(Errors.MarketDoesNotExist.selector);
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
		vm.startPrank(owner);

		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.buyOutcomeTokens(
			marketId,
			invalidInvestmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}

	function test_revertIf_MarketClosed() public {
		string memory question = "Will closed market test pass?";
		uint256 marketId = _createMarket(question);
		_addLiquidity(marketId, owner);
		vm.startPrank(owner);

		fpmmRouter.closeMarket(
			keccak256(abi.encodePacked(address(owner), question)),
			0,
			marketId
		);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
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
		// Approve FPMMRouterV2 to spend tokens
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
