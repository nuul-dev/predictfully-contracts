// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Errors} from "../../src/interfaces/Errors.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";
import {IWhitelist} from "../../lib/helpers/src/interfaces/IWhitelist.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

contract CloseMarketTest is Test {
	FPMMRouterV2 fpmmRouter;
	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);
	IConditionalTokens conditionalTokens =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);
	Whitelist whitelist;

	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;

	uint256 outcomeIndex = 0;

	address user0 = address(0x1);
	address user1 = address(0x2);

	bytes32 questionID = keccak256("Will test testing test21231231");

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
		fpmmRouter.setRewarder(address(rewarder));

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

	function test_closeMarket() public {
		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1; // Outcome 0 wins
		payouts[1] = 0; // Outcome 1 loses

		uint256 marketID = _createMarket();

		_buyOutcomeTokens(marketID, user0);
		_buyOutcomeTokens(marketID, user1);

		uint256 user0BalanceBefore = rewarder.balanceOf(user0);
		uint256 user1BalanceBefore = rewarder.balanceOf(user1);

		console.log("user0BalanceBefore", user0BalanceBefore);
		console.log("user1BalanceBefore", user1BalanceBefore);

		vm.prank(owner);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);

		uint256 user0BalanceAfter = rewarder.balanceOf(user0);
		uint256 user1BalanceAfter = rewarder.balanceOf(user1);

		assertGt(user0BalanceAfter, user0BalanceBefore);
		assertGt(user1BalanceAfter, user1BalanceBefore);

		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);
	}

	function _createMarket() internal returns (uint256 marketID) {
		uint256 fee = 0;
		uint256 investmentAmount = 1000000000000000000;

		uint256 outComeSlots = 2;

		vm.startPrank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		marketID = fpmmRouter.createMarket(
			collateralToken,
			1000000000000000000,
			fee,
			questionID,
			outComeSlots
		);

		vm.stopPrank();

		return marketID;
	}

	function test_closeMarket_reverts_if_not_in_whitelist() public {
		uint256 marketID = _createMarket();
		vm.prank(user0);
		vm.expectRevert(IWhitelist.NotWhitelisted.selector);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);
	}

	function test_closeMarket_reverts_if_market_is_already_closed() public {
		uint256 marketID = _createMarket();
		vm.prank(owner);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);

		vm.prank(owner);
		vm.expectRevert(Errors.MarketAlreadyClosed.selector);
		fpmmRouter.closeMarket(questionID, outcomeIndex, marketID);
	}

	function _buyOutcomeTokens(
		uint256 marketID,
		address buyer
	) internal returns (uint256 tokensBought) {
		uint256 investmentAmount = 100000000;
		uint256 minOutcomeTokensToBuy = 1;

		deal(collateralToken, buyer, investmentAmount);

		vm.startPrank(buyer);

		IERC20(collateralToken).approve(address(rewarder), investmentAmount);
		rewarder.deposit(investmentAmount);

		vm.stopPrank();

		deal(collateralToken, address(rewarder), investmentAmount);

		vm.prank(owner);
		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

		vm.prank(address(rewarder));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		vm.prank(owner);
		tokensBought = fpmmRouter.buyOutcomeTokens(
			marketID,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}
}
