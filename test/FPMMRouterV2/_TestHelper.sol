// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {IERC1155} from "openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Whitelist} from "lib/helpers/src/Whitelist.sol";
import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";

contract TestHelper is Test {
	FPMMRouterV2 fpmmRouter;
	Whitelist whitelist;
	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);

	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;

	uint256 fundingAmount = 10000000000000000000000000000;
	uint256 outcomeIndex = 1;
	uint256 minOutcomeTokensToBuy = 1;

	address randomUser1 = makeAddr("randomUser1");
	address randomUser2 = makeAddr("randomUser2");

	string question = "question for createMarket";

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

	function _createMarket(
		string memory createMarketQuestion,
		uint256 funding
	) public returns (uint256 marketID, IFixedProductMarketMaker fpmm) {
		uint256 fee = 500;

		bytes32 questionID = keccak256(
			abi.encodePacked(address(owner), createMarketQuestion)
		);
		uint256 outComeSlots = 2;

		vm.startPrank(owner);
		if (funding > 0)
			IERC20(collateralToken).approve(address(fpmmRouter), funding);

		marketID = fpmmRouter.createMarket(
			collateralToken,
			funding,
			fee,
			questionID,
			outComeSlots
		);
		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		fpmm = IFixedProductMarketMaker(marketAddress);
		vm.stopPrank();
	}

	function _buyOutcomeTokens(
		uint256 marketID,
		address buyer
	) internal returns (uint256 tokensBought) {
		fundingAmount = 100000000;
		minOutcomeTokensToBuy = 1;

		deal(collateralToken, buyer, fundingAmount);

		vm.startPrank(buyer);

		IERC20(collateralToken).approve(address(rewarder), fundingAmount);
		rewarder.deposit(fundingAmount);

		vm.stopPrank();

		deal(collateralToken, address(rewarder), fundingAmount);
		vm.prank(owner);

		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

		// Give approval from REWARDER to fpmmRouter for selling tokens
		vm.prank(address(rewarder));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		vm.prank(owner);
		tokensBought = fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}

	function _addLiquidity(
		uint256 marketID,
		address provider
	) internal returns (uint256 sharesMinted) {
		uint256[] memory distributionHint = new uint256[](2);

		distributionHint[0] = 50;
		distributionHint[1] = 50;

		deal(collateralToken, provider, fundingAmount);

		vm.startPrank(provider);
		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

		sharesMinted = fpmmRouter.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			collateralToken
		);
		vm.stopPrank();
	}

	function _depositInRewarder(address depositer, uint256 amount) internal {
		vm.startPrank(depositer);
		IERC20(collateralToken).approve(address(rewarder), amount * 2);
		rewarder.deposit(amount);
		vm.stopPrank();

		vm.prank(address(rewarder));
		IERC20(collateralToken).approve(address(fpmmRouter), amount);
	}
}
