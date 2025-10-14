// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";
import {Whitelist} from "lib/helpers/src/Whitelist.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {console} from "forge-std/console.sol";

contract AddLiquidityTest is Test {
	FPMMRouterV2 fpmmRouter;
	Whitelist whitelist;

	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	uint256 fundingAmount = 1000000000000000000;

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
			"initialize(address,address,address)",
			owner,
			address(whitelist),
			address(0)
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouterV2(address(proxy));

		// console.log("whitelist in router", fpmmRouter.whitelistContract());
		vm.stopPrank();
	}

	function test_addLiquidity_LPTokensGoToProvider() public {
		uint256 marketId = createMarket();
		address provider = makeAddr("provider");

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 50;

		uint256[] memory positionIds = fpmmRouter.getPositionIds(marketId);
		console.log("positionIds", positionIds[0]);
		console.log("positionIds", positionIds[1]);
		console.log("==================================");
		console.log("positionIds", positionIds[0]);
		console.log("positionIds", positionIds[1]);
		console.log("==================================");
		console.log("positionIds", positionIds[0]);
		console.log("positionIds", positionIds[1]);
		console.log("==================================");
		console.log("positionIds", positionIds[0]);
		console.log("positionIds", positionIds[1]);
		console.log("==================================");

		// Give provider tokens
		deal(collateralToken, provider, fundingAmount);

		// Get market address to check LP token balance
		address marketAddress = fpmmRouter.getMarketAddress(marketId);
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(marketAddress);

		// Check initial balances
		uint256 providerLPBalanceBefore = fpmm.balanceOf(provider);
		uint256 contractLPBalanceBefore = fpmm.balanceOf(address(fpmmRouter));

		vm.startPrank(provider);
		// Approve FPMMRouterV2 to spend tokens
		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

		uint256 sharesMinted = fpmmRouter.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint,
			collateralToken
		);
		vm.stopPrank();

		// Check final balances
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

		console.log("Provider LP balance before:", providerLPBalanceBefore);
		console.log("Provider LP balance after:", providerLPBalanceAfter);
		console.log("Contract LP balance before:", contractLPBalanceBefore);
		console.log("Contract LP balance after:", contractLPBalanceAfter);
		console.log("Shares minted:", sharesMinted);
	}

	function test_revertIf_fundingZeroAmount() public {
		uint256 marketId = createMarket();

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 50;

		uint256 invalidFundingAmount = 0;

		vm.prank(owner);
		vm.expectRevert(Errors.ZeroAmount.selector);
		fpmmRouter.addLiquidity(
			marketId,
			invalidFundingAmount,
			distributionHint,
			collateralToken
		);
	}

	function test_revertIf_InvalidDistributionHintLength() public {
		uint256 marketId = createMarket();

		uint256[] memory distributionHint = new uint256[](3);
		distributionHint[0] = 50;
		distributionHint[1] = 50;
		distributionHint[2] = 0;

		vm.expectRevert(Errors.InvalidDistributionHintLength.selector);
		fpmmRouter.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint,
			collateralToken
		);
	}

	function createMarket() public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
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

		return marketId;
	}
}
