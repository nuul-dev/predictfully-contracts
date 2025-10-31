// // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.24;

// import {Test} from "forge-std/Test.sol";
// import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
// import {Errors} from "../../src/interfaces/Errors.sol";
// import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
// import {DevConfig} from "../../test/devConfig.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {Whitelist} from "../../lib/helpers/src/Whitelist.sol";
// import {console} from "forge-std/console.sol";

// contract RemoveLiquidityTest is Test {
// 	FPMMRouterV2 fpmmRouter;
// 	address owner = DevConfig.OWNER;
// 	address collateralToken = DevConfig.COLLATERAL_TOKEN;
// 	address factory = DevConfig.FACTORY;
// 	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
// 	Whitelist whitelist;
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
// 			address(0)
// 		);

// 		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);

// 		fpmmRouter = FPMMRouterV2(address(proxy));
// 		vm.stopPrank();

// 		deal(
// 			collateralToken,
// 			address(fpmmRouter),
// 			1000000000000000000 * 10 ** 6
// 		); // 1,000,000
// 	}

// 	function test_removeLiquidity() public {
// 		uint256 marketID = createMarket("Will lalala lalale?");
// 		uint256 sharesMinted = addLiquidity(marketID, owner);

// 		console.log("Shares minted:", sharesMinted);
// 		console.log("Market ID:", marketID);

// 		vm.startPrank(owner);
// 		uint256 balanceBefore = IERC20(collateralToken).balanceOf(owner);

// 		// Get market address and approve LP tokens
// 		address marketAddress = fpmmRouter.getMarketAddress(marketID);
// 		IERC20(marketAddress).approve(address(fpmmRouter), sharesMinted);

// 		fpmmRouter.removeLiquidity(marketID, sharesMinted);

// 		uint256 balanceAfter = IERC20(collateralToken).balanceOf(owner);
// 		console.log("Balance before:", balanceBefore);
// 		console.log("Balance after:", balanceAfter);
// 		assertGt(balanceAfter, balanceBefore);
// 		vm.stopPrank();
// 	}

// 	function test_removeLiquidity_closedMarket() public {
// 		uint256 marketID = createMarket("Will lalala lalale12?");
// 		uint256 sharesMinted = addLiquidity(marketID, owner);

// 		console.log("Shares minted:", sharesMinted);
// 		console.log("Market ID:", marketID);

// 		vm.startPrank(owner);
// 		uint256 balanceBefore = IERC20(collateralToken).balanceOf(owner);

// 		// Get market address and approve LP tokens
// 		address marketAddress = fpmmRouter.getMarketAddress(marketID);
// 		IERC20(marketAddress).approve(address(fpmmRouter), sharesMinted);

// 		// Get the correct questionID for this market
// 		string memory question = "Will lalala lalale12?";
// 		bytes32 questionID = keccak256(abi.encodePacked(address(0), question));

// 		uint256[] memory payouts = new uint256[](2);
// 		payouts[0] = 1;
// 		payouts[1] = 0;

// 		vm.stopPrank();

// 		vm.prank(address(fpmmRouter));
// 		IConditionalTokens(conditionalTokens).reportPayouts(
// 			questionID,
// 			payouts
// 		);
// 		vm.startPrank(owner);

// 		fpmmRouter.removeLiquidity(marketID, sharesMinted);

// 		uint256 balanceAfter = IERC20(collateralToken).balanceOf(owner);
// 		console.log("Balance before:", balanceBefore);
// 		console.log("Balance after:", balanceAfter);
// 		assertGt(balanceAfter, balanceBefore);
// 		vm.stopPrank();
// 	}

// 	function test_revertIf_invalidSharesToBurn() public {
// 		uint256 invalidSharesToBurn = 0;

// 		uint256 marketID = createMarket("Will lalala lalale?");

// 		vm.expectRevert(Errors.ZeroAmount.selector);
// 		fpmmRouter.removeLiquidity(marketID, invalidSharesToBurn);
// 	}

// 	function createMarket(
// 		string memory question
// 	) public returns (uint256 marketID) {
// 		uint256 fee = 500;

// 		bytes32 questionID = keccak256(abi.encodePacked(address(0), question));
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
// 		uint256 fundingAmount = 1000000000000000000;
// 		uint256[] memory distributionHint = new uint256[](2);

// 		distributionHint[0] = 50;
// 		distributionHint[1] = 50;

// 		vm.startPrank(provider);
// 		deal(collateralToken, provider, 1000000000000000000 * 10 ** 6); // 1,000,000 USDC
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
