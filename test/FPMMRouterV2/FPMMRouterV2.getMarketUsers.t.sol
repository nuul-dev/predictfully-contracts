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

// contract GetMarketUsers is Test {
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

// 		deal(collateralToken, owner, investmentAmount * 10 ** 18); // 1,000,000 USDC
// 	}

// 	function test_getMarketUsers() public {
// 		string memory question = "la123sg";
// 		address buyer1 = makeAddr("buyer1");
// 		address buyer2 = makeAddr("buyer2");

// 		address[] memory buyers = new address[](2);
// 		buyers[0] = buyer1;
// 		buyers[1] = buyer2;

// 		console.log(buyers[0]);
// 		console.log(buyers[1]);

// 		// vm.startPrank(owner);
// 		uint256 marketID = _createMarket(question);
// 		_buyOutcomeTokens(marketID, buyer1);
// 		_buyOutcomeTokens(marketID, buyer2);

// 		address[] memory users = fpmmRouter.getMarketUsers(marketID);

// 		assertEq(users, buyers);
// 	}

// 	function _createMarket(
// 		string memory question
// 	) public returns (uint256 marketID) {
// 		uint256 fee = 500;

// 		bytes32 questionID = keccak256(
// 			abi.encodePacked(address(owner), question)
// 		);
// 		uint256 outComeSlots = 2;

// 		vm.startPrank(owner);
// 		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

// 		marketID = fpmmRouter.createMarket(
// 			collateralToken,
// 			investmentAmount,
// 			fee,
// 			questionID,
// 			outComeSlots
// 		);
// 		vm.stopPrank();

// 		return marketID;
// 	}

// 	function _buyOutcomeTokens(
// 		uint256 marketID,
// 		address buyer
// 	) internal returns (uint256 tokensBought) {
// 		investmentAmount = 100000000;
// 		minOutcomeTokensToBuy = 1;

// 		deal(collateralToken, buyer, investmentAmount);

// 		vm.startPrank(buyer);

// 		IERC20(collateralToken).approve(address(rewarder), investmentAmount);
// 		rewarder.deposit(investmentAmount);

// 		vm.stopPrank();

// 		deal(collateralToken, address(rewarder), investmentAmount);
// 		vm.prank(owner);

// 		IERC20(collateralToken).approve(address(fpmmRouter), investmentAmount);

// 		// Give approval from REWARDER to fpmmRouter for selling tokens
// 		vm.prank(address(rewarder));
// 		IConditionalTokens(conditionalTokens).setApprovalForAll(
// 			address(fpmmRouter),
// 			true
// 		);

// 		vm.prank(owner);
// 		tokensBought = fpmmRouter.buyOutcomeTokens(
// 			marketID,
// 			investmentAmount,
// 			outcomeIndex,
// 			minOutcomeTokensToBuy,
// 			buyer
// 		);
// 	}
// }
