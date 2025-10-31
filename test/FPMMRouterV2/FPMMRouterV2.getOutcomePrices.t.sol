// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import {Test} from "forge-std/Test.sol";
// import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
// import {Errors} from "../../src/interfaces/Errors.sol";
// import {IRewarder} from "../../src/interfaces/external/IRewarder.sol";
// import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
// import {DevConfig} from "../../test/devConfig.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";
// import {console} from "forge-std/console.sol";

// contract GetOutcomePrices is Test {
// 	FPMMRouterV2 fpmmRouter;
// 	IRewarder rewarder = IRewarder(0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716);
// 	Whitelist whitelist;
// 	address owner = DevConfig.OWNER;
// 	address collateralToken = DevConfig.COLLATERAL_TOKEN;
// 	address factory = DevConfig.FACTORY;
// 	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
// 	address randomUser = DevConfig.RANDOM_USER;

// 	uint256 investmentAmount = 10000000000000000000000000000;
// 	uint256 outcomeIndex = 1;
// 	uint256 minOutcomeTokensToBuy = 1;

// 	address buyer = address(0x1234567890123456789012345678901234567890);

// 	function setUp() public {
// 		vm.createSelectFork(DevConfig.RPC_URL);

// 		vm.startPrank(owner);

// 		Whitelist whitelistImpl = new Whitelist();
// 		bytes memory whitelistData = abi.encodeWithSignature("initialize()");
// 		ERC1967Proxy whitelistProxy = new ERC1967Proxy(
// 			address(whitelistImpl),
// 			whitelistData
// 		);
// 		whitelist = Whitelist(address(whitelistProxy));

// 		FPMMRouterV2 impl = new FPMMRouterV2(
// 			DevConfig.FACTORY,
// 			DevConfig.CONDITIONAL_TOKENS,
// 			DevConfig.POINTS_ADDRESS
// 		);

// 		bytes memory data = abi.encodeWithSignature(
// 			"initialize(address,address,address)",
// 			owner,
// 			address(whitelist),
// 			address(rewarder)
// 		);

// 		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);

// 		fpmmRouter = FPMMRouterV2(address(proxy));
// 		fpmmRouter.setRewarder(address(rewarder));

// 		rewarder.setRouterAddress(address(fpmmRouter));
// 		rewarder.setConditionalTokens(address(conditionalTokens));
// 		rewarder.addToWhitelist(address(fpmmRouter));
// 		rewarder.addToWhitelist(owner);

// 		vm.stopPrank();

// 		vm.prank(address(rewarder));
// 		IConditionalTokens(conditionalTokens).setApprovalForAll(
// 			address(fpmmRouter),
// 			true
// 		);

// 		vm.prank(address(rewarder));
// 		IConditionalTokens(conditionalTokens).setApprovalForAll(
// 			address(conditionalTokens),
// 			true
// 		);

// 		deal(
// 			collateralToken,
// 			address(fpmmRouter),
// 			1000000000000000000 * 10 ** 6
// 		); // 1,000,000
// 	}

// 	function test_ReturnsCorrectPricesForBalancedMarket() public {
// 		uint256 marketID = _createMarket("Will test pass?");
// 		addLiquidity(marketID, owner);

// 		uint256[] memory prices = fpmmRouter.getOutcomePrices(marketID);

// 		assertEq(prices.length, 2, "Should return 2 prices for binary market");

// 		// For balanced market (50/50), both prices should be around 0.5 * 1e18
// 		assertApproxEqRel(
// 			prices[0],
// 			5e17,
// 			1e16,
// 			"First outcome price should be ~0.5"
// 		);
// 		assertApproxEqRel(
// 			prices[1],
// 			5e17,
// 			1e16,
// 			"Second outcome price should be ~0.5"
// 		);

// 		// Prices should sum to 1e18
// 		assertApproxEqAbs(
// 			prices[0] + prices[1],
// 			1e18,
// 			1e15,
// 			"Prices should sum to 1"
// 		);
// 	}

// 	function test_ReturnsCorrectPricesAfterTrade() public {
// 		uint256 marketID = _createMarket("Will trade affect prices?");
// 		addLiquidity(marketID, owner);

// 		// Buy outcome 0 tokens to shift prices
// 		investmentAmount = 1e18;
// 		deal(collateralToken, randomUser, investmentAmount);

// 		vm.startPrank(randomUser);
// 		IERC20(collateralToken).approve(
// 			address(rewarder),
// 			investmentAmount * 2
// 		);
// 		rewarder.deposit(investmentAmount);
// 		vm.stopPrank();

// 		vm.startPrank(owner);
// 		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);
// 		fpmmRouter.buyOutcomeTokens(
// 			marketID,
// 			investmentAmount,
// 			0,
// 			1,
// 			randomUser
// 		);
// 		vm.stopPrank();

// 		uint256[] memory prices = fpmmRouter.getOutcomePrices(marketID);

// 		console.log("new prices", prices[0], prices[1]);

// 		// After buying outcome 0, its price should increase
// 		assertGt(
// 			prices[0],
// 			5e17,
// 			"Outcome 0 price should increase after buying"
// 		);
// 		assertLt(
// 			prices[1],
// 			5e17,
// 			"Outcome 1 price should decrease after buying outcome 0"
// 		);

// 		// Prices should still sum to approximately 1e18
// 		assertApproxEqAbs(
// 			prices[0] + prices[1],
// 			1e18,
// 			1e15,
// 			"Prices should still sum to 1"
// 		);
// 	}

// 	function test_RevertWhen_MarketDoesNotExist() public {
// 		uint256 invalidMarketID = 999;

// 		vm.expectRevert(Errors.MarketDoesNotExist.selector);
// 		fpmmRouter.getOutcomePrices(invalidMarketID);
// 	}

// 	function _createMarket(
// 		string memory question
// 	) public returns (uint256 marketID) {
// 		uint256 fee = 500;

// 		bytes32 questionID = keccak256(
// 			abi.encodePacked(address(owner), question)
// 		);
// 		uint256 outComeSlots = 2;

// 		vm.prank(owner);
// 		marketID = fpmmRouter.createMarket(
// 			collateralToken,
// 			0,
// 			fee,
// 			questionID,
// 			outComeSlots
// 		);

// 		return marketID;
// 	}

// 	function addLiquidity(
// 		uint256 marketID,
// 		address provider
// 	) public returns (uint256 sharesMinted) {
// 		uint256 fundingAmount = 1e18;
// 		uint256[] memory distributionHint = new uint256[](2);

// 		distributionHint[0] = 50;
// 		distributionHint[1] = 50;

// 		deal(collateralToken, provider, fundingAmount);

// 		vm.startPrank(provider);
// 		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

// 		sharesMinted = fpmmRouter.addLiquidity(
// 			marketID,
// 			fundingAmount,
// 			distributionHint,
// 			collateralToken
// 		);
// 		vm.stopPrank();
// 	}
// }
