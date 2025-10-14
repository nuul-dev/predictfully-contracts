// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Whitelist} from "lib/helpers/src/Whitelist.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract CalculateBuyAmountTest is Test {
	Whitelist whitelist;
	FPMMRouterV2 fpmmRouter;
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
			"initialize(address,address,address)",
			owner,
			address(whitelist),
			address(rewarder)
		);

		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);

		fpmmRouter = FPMMRouterV2(address(proxy));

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

	function test_calculateSharesBuyAmount() public {
		investmentAmount = 1000000000000000000;

		uint256 marketId = _createMarket(investmentAmount);

		uint256 sharesAmount = fpmmRouter.calculateSharesBuyAmount(
			marketId,
			outcomeIndex,
			investmentAmount
		);

		assertTrue(sharesAmount > 0);
	}

	function test_calculateSharesBuyAmount_with_zero_liquidity() public {
		uint256 marketId = _createMarket(0);
		_buyOutcomeTokens(marketId);

		uint256[10] memory sharesAmount = rewarder.getUserMarketOutcomeTokens(
			buyer,
			marketId
		);
		assertTrue(sharesAmount[outcomeIndex] > 0);
	}

	function _createMarket(
		uint256 _investmentAmount
	) internal returns (uint256 marketId) {
		uint256 fee = 0;
		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
		uint256 outComeSlots = 2;

		vm.startPrank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), _investmentAmount);

		marketId = fpmmRouter.createMarket(
			collateralToken,
			_investmentAmount,
			fee,
			questionId,
			outComeSlots
		);

		return marketId;
	}

	function _buyOutcomeTokens(
		uint256 marketId
	) internal returns (uint256 tokensBought) {
		investmentAmount = 100000000;
		minOutcomeTokensToBuy = 1;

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

	function _addLiquidity(
		uint256 marketId,
		address provider
	) internal returns (uint256 sharesMinted) {
		uint256 fundingAmount = 1;
		uint256[] memory distributionHint = new uint256[](0);
		vm.startPrank(provider);

		deal(collateralToken, provider, fundingAmount * 10 ** 18); // 1,000,000 USDC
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
