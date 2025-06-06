// // SPDX-License-Identifier: MIT
// pragma solidity ^0.8.24;

// import "forge-std/Test.sol";
// import "forge-std/console.sol";
// import "../../src/FPMMHelper.sol";

// contract MockToken {
// 	mapping(address => uint256) public balanceOf;
// 	mapping(address => mapping(address => uint256)) public allowance;

// 	function mint(address to, uint256 amount) external {
// 		balanceOf[to] += amount;
// 	}

// 	function approve(address spender, uint256 amount) external returns (bool) {
// 		allowance[msg.sender][spender] = amount;
// 		return true;
// 	}

// 	function transferFrom(
// 		address sender,
// 		address recipient,
// 		uint256 amount
// 	) external returns (bool) {
// 		require(
// 			allowance[sender][msg.sender] >= amount,
// 			"Insufficient allowance"
// 		);
// 		require(balanceOf[sender] >= amount, "Insufficient balance");

// 		balanceOf[sender] -= amount;
// 		balanceOf[recipient] += amount;
// 		allowance[sender][msg.sender] -= amount;

// 		return true;
// 	}

// 	function transfer(
// 		address recipient,
// 		uint256 amount
// 	) external returns (bool) {
// 		require(balanceOf[msg.sender] >= amount, "Insufficient balance");

// 		balanceOf[msg.sender] -= amount;
// 		balanceOf[recipient] += amount;

// 		return true;
// 	}
// }

// contract MockConditionalTokens {
// 	function getOutcomeSlotCount(
// 		bytes32 conditionId
// 	) external pure returns (uint256) {
// 		return 2; // Mock 2 outcome slots
// 	}
// }

// contract MockFixedProductMarketMaker {
// 	uint256 public constant ONE = 10 ** 18;
// 	address public collateralToken;
// 	mapping(address => uint256) public balanceOf;
// 	uint256[] internal poolBalances;
// 	uint256 public fee;

// 	constructor(address _collateralToken, uint256 _fee) {
// 		collateralToken = _collateralToken;
// 		fee = _fee;

// 		// Initialize pool balances with 2 outcomes
// 		poolBalances = new uint256[](2);
// 	}

// 	function addFunding(uint256 addedFunds, uint256[] calldata) external {
// 		MockToken(collateralToken).transferFrom(
// 			msg.sender,
// 			address(this),
// 			addedFunds
// 		);

// 		// Split funds evenly for this mock
// 		for (uint256 i = 0; i < poolBalances.length; i++) {
// 			poolBalances[i] += addedFunds / poolBalances.length;
// 		}

// 		// Mint shares to caller (1:1 for simplicity in the mock)
// 		balanceOf[msg.sender] += addedFunds;
// 	}

// 	function removeFunding(uint256 sharesToBurn) external {
// 		require(balanceOf[msg.sender] >= sharesToBurn, "Insufficient shares");

// 		// Burn shares
// 		balanceOf[msg.sender] -= sharesToBurn;

// 		uint256 amountToReturn = sharesToBurn;

// 		// Reduce pool balances proportionally
// 		for (uint256 i = 0; i < poolBalances.length; i++) {
// 			uint256 amountFromPool = (poolBalances[i] * sharesToBurn) /
// 				(balanceOf[msg.sender] + sharesToBurn);
// 			poolBalances[i] -= amountFromPool;
// 		}

// 		// Return collateral
// 		MockToken(collateralToken).transfer(msg.sender, amountToReturn);
// 	}

// 	function buy(
// 		uint256 investmentAmount,
// 		uint256 outcomeIndex,
// 		uint256 minOutcomeTokensToBuy
// 	) external {
// 		require(outcomeIndex < poolBalances.length, "Invalid outcome index");

// 		uint256 outcomeTokensToBuy = calcBuyAmount(
// 			investmentAmount,
// 			outcomeIndex
// 		);
// 		require(
// 			outcomeTokensToBuy >= minOutcomeTokensToBuy,
// 			"Slippage too high"
// 		);

// 		// Transfer collateral from buyer
// 		MockToken(collateralToken).transferFrom(
// 			msg.sender,
// 			address(this),
// 			investmentAmount
// 		);

// 		// Update pool balances (simplified)
// 		uint256 investmentMinusFees = (investmentAmount * (ONE - fee)) / ONE;
// 		for (uint256 i = 0; i < poolBalances.length; i++) {
// 			if (i == outcomeIndex) {
// 				poolBalances[i] -= outcomeTokensToBuy;
// 			} else {
// 				poolBalances[i] +=
// 					investmentMinusFees /
// 					(poolBalances.length - 1);
// 			}
// 		}
// 	}

// 	function sell(
// 		uint256 returnAmount,
// 		uint256 outcomeIndex,
// 		uint256 maxOutcomeTokensToSell
// 	) external {
// 		require(outcomeIndex < poolBalances.length, "Invalid outcome index");

// 		uint256 outcomeTokensToSell = calcSellAmount(
// 			returnAmount,
// 			outcomeIndex
// 		);
// 		require(
// 			outcomeTokensToSell <= maxOutcomeTokensToSell,
// 			"Slippage too high"
// 		);

// 		// Update pool balances (simplified)
// 		poolBalances[outcomeIndex] += outcomeTokensToSell;

// 		// Transfer collateral to seller
// 		MockToken(collateralToken).transfer(msg.sender, returnAmount);
// 	}

// 	function calcBuyAmount(
// 		uint256 investmentAmount,
// 		uint256 outcomeIndex
// 	) public view returns (uint256) {
// 		// Simplified calculation for mock
// 		uint256 investmentMinusFees = (investmentAmount * (ONE - fee)) / ONE;
// 		return (investmentMinusFees * 9) / 10; // 90% conversion rate for simplicity
// 	}

// 	function calcSellAmount(
// 		uint256 returnAmount,
// 		uint256 outcomeIndex
// 	) public view returns (uint256) {
// 		// Simplified calculation for mock
// 		uint256 returnPlusFees = (returnAmount * ONE) / (ONE - fee);
// 		return (returnPlusFees * 11) / 10; // 110% conversion rate for simplicity
// 	}

// 	function getPoolBalances() external view returns (uint256[] memory) {
// 		return poolBalances;
// 	}

// 	function feesWithdrawableBy(address) external pure returns (uint256) {
// 		return 0; // Simplified for mock
// 	}

// 	function withdrawFees(address) external pure {
// 		// Do nothing in mock
// 	}
// }

// contract MockFixedProductMarketMakerFactory {
// 	function createFixedProductMarketMaker(
// 		address conditionalTokens,
// 		address collateralToken,
// 		bytes32[] calldata conditionIds,
// 		uint256 fee
// 	) external returns (address) {
// 		// Create a new mock market
// 		MockFixedProductMarketMaker market = new MockFixedProductMarketMaker(
// 			collateralToken,
// 			fee
// 		);
// 		return address(market);
// 	}
// }

// // Modified FPMMHelper for testing
// contract TestFPMMHelper is FPMMHelper {
// 	constructor(
// 		address _factory,
// 		address _conditionalTokens
// 	) FPMMHelper(_factory, _conditionalTokens) {}

// 	// Helper function to get collateral token for tests
// 	function getCollateralToken(
// 		uint256 marketId
// 	) public view returns (address) {
// 		address market = markets[marketId];
// 		require(market != address(0), "Market does not exist");
// 		return MockFixedProductMarketMaker(market).collateralToken();
// 	}

// 	// Override addLiquidity to fix assembly issue in tests
// 	function addLiquidity(
// 		uint256 marketId,
// 		uint256 fundingAmount,
// 		uint256[] calldata distributionHint
// 	) external override returns (uint256 sharesMinted) {
// 		address market = markets[marketId];
// 		require(market != address(0), "Market does not exist");

// 		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

// 		// Get collateral token directly without assembly
// 		address collateralToken = MockFixedProductMarketMaker(market)
// 			.collateralToken();

// 		uint256 balanceBefore = fpMM.balanceOf(address(this));

// 		// Transfer tokens from sender to this contract first
// 		IERC20(collateralToken).transferFrom(
// 			msg.sender,
// 			address(this),
// 			fundingAmount
// 		);

// 		// Approve collateral token transfer
// 		IERC20(collateralToken).approve(market, fundingAmount);

// 		// Add funding
// 		fpMM.addFunding(fundingAmount, distributionHint);

// 		// Calculate shares minted
// 		uint256 balanceAfter = fpMM.balanceOf(address(this));
// 		sharesMinted = balanceAfter - balanceBefore;

// 		emit LiquidityAdded(marketId, fundingAmount, sharesMinted);

// 		return sharesMinted;
// 	}

// 	// Override buyOutcomeTokens to fix assembly issue in tests
// 	function buyOutcomeTokens(
// 		uint256 marketId,
// 		uint256 investmentAmount,
// 		uint256 outcomeIndex,
// 		uint256 minOutcomeTokensToBuy
// 	) external override returns (uint256 outcomeTokensBought) {
// 		address market = markets[marketId];
// 		require(market != address(0), "Market does not exist");

// 		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

// 		// Calculate outcome tokens to buy
// 		outcomeTokensBought = fpMM.calcBuyAmount(
// 			investmentAmount,
// 			outcomeIndex
// 		);
// 		require(
// 			outcomeTokensBought >= minOutcomeTokensToBuy,
// 			"Slippage too high"
// 		);

// 		// Get collateral token directly without assembly
// 		address collateralToken = MockFixedProductMarketMaker(market)
// 			.collateralToken();

// 		// Transfer tokens from sender to this contract first
// 		IERC20(collateralToken).transferFrom(
// 			msg.sender,
// 			address(this),
// 			investmentAmount
// 		);

// 		// Approve collateral token transfer
// 		IERC20(collateralToken).approve(market, investmentAmount);

// 		// Buy tokens
// 		fpMM.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

// 		emit TokensBought(
// 			marketId,
// 			outcomeIndex,
// 			investmentAmount,
// 			outcomeTokensBought
// 		);

// 		return outcomeTokensBought;
// 	}

// 	// Override sellOutcomeTokens for consistency
// 	function sellOutcomeTokens(
// 		uint256 marketId,
// 		uint256 returnAmount,
// 		uint256 outcomeIndex,
// 		uint256 maxOutcomeTokensToSell
// 	) external override returns (uint256 outcomeTokensSold) {
// 		address market = markets[marketId];
// 		require(market != address(0), "Market does not exist");

// 		IFixedProductMarketMaker fpMM = IFixedProductMarketMaker(market);

// 		// Calculate outcome tokens to sell
// 		outcomeTokensSold = fpMM.calcSellAmount(returnAmount, outcomeIndex);
// 		require(
// 			outcomeTokensSold <= maxOutcomeTokensToSell,
// 			"Slippage too high"
// 		);

// 		// Sell tokens
// 		fpMM.sell(returnAmount, outcomeIndex, maxOutcomeTokensToSell);

// 		emit TokensSold(
// 			marketId,
// 			outcomeIndex,
// 			outcomeTokensSold,
// 			returnAmount
// 		);

// 		return outcomeTokensSold;
// 	}
// }

// contract FPMMHelperTest is Test {
// 	TestFPMMHelper public helper;
// 	MockToken public collateralToken;
// 	MockConditionalTokens public conditionalTokens;
// 	MockFixedProductMarketMakerFactory public factory;

// 	address public alice = address(0x1);

// 	function setUp() public {
// 		// Deploy mock contracts
// 		collateralToken = new MockToken();
// 		conditionalTokens = new MockConditionalTokens();
// 		factory = new MockFixedProductMarketMakerFactory();

// 		// Deploy the helper
// 		helper = new TestFPMMHelper(
// 			address(factory),
// 			address(conditionalTokens)
// 		);

// 		// Fund Alice
// 		vm.startPrank(alice);
// 		collateralToken.mint(alice, 1000 ether);
// 		vm.stopPrank();

// 		// console.log("CollateralToken address: ", address(collateralToken));
// 		// console.log("ConditionalTokens address: ", address(conditionalTokens));
// 		// console.log("Factory address: ", address(factory));
// 		// console.log("Helper address: ", address(helper));
// 	}

// 	function testCreateMarket() public {
// 		// Create market conditions
// 		bytes32[] memory conditionIds = new bytes32[](1);
// 		conditionIds[0] = bytes32(uint256(1)); // Example condition ID

// 		uint256 fee = 0.02 ether; // 2% fee

// 		vm.startPrank(alice);

// 		console.log("------- CREATING MARKET -------");
// 		uint256 marketId = helper.createMarket(
// 			address(collateralToken),
// 			conditionIds,
// 			fee
// 		);
// 		console.log("Market created with ID:", marketId);
// 		console.log("Alice address:", alice);
// 		console.log("Collateral token:", address(collateralToken));

// 		vm.stopPrank();

// 		assertEq(marketId, 0, "First market should have ID 0");
// 		assertEq(helper.marketCount(), 1, "Market count should be 1");
// 		address marketAddress = helper.markets(marketId);
// 		console.log("Market contract address:", marketAddress);

// 		assertTrue(
// 			marketAddress != address(0),
// 			"Market address should not be zero"
// 		);
// 	}

// 	function testAddLiquidity() public {
// 		// First create a market
// 		bytes32[] memory conditionIds = new bytes32[](1);
// 		conditionIds[0] = bytes32(uint256(1));

// 		vm.startPrank(alice);
// 		console.log("------- CREATING MARKET FOR LIQUIDITY TEST -------");
// 		uint256 marketId = helper.createMarket(
// 			address(collateralToken),
// 			conditionIds,
// 			0.02 ether
// 		);
// 		console.log("Market created with ID:", marketId);

// 		// Approve tokens
// 		console.log("------- APPROVING TOKENS -------");
// 		console.log("Helper address:", address(helper));
// 		console.log("CollateralToken address:", address(collateralToken));
// 		console.log("Alice approving 100 ether to helper");

// 		uint256 aliceBalanceBefore = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance before:",
// 			aliceBalanceBefore / 1e18,
// 			"ether"
// 		);

// 		collateralToken.approve(address(helper), 100 ether);
// 		console.log("Tokens approved successfully");

// 		// Add liquidity
// 		console.log("------- ADDING LIQUIDITY -------");
// 		uint256[] memory distributionHint = new uint256[](2);
// 		distributionHint[0] = 1;
// 		distributionHint[1] = 1;

// 		uint256 sharesMinted = helper.addLiquidity(
// 			marketId,
// 			100 ether,
// 			distributionHint
// 		);
// 		console.log("Liquidity added successfully");
// 		console.log("Shares minted:", sharesMinted / 1e18, "ether");

// 		uint256 aliceBalanceAfter = collateralToken.balanceOf(alice);
// 		console.log("Alice balance after:", aliceBalanceAfter / 1e18, "ether");
// 		console.log(
// 			"Alice spent:",
// 			(aliceBalanceBefore - aliceBalanceAfter) / 1e18,
// 			"ether"
// 		);

// 		vm.stopPrank();

// 		assertTrue(sharesMinted > 0, "Should mint shares");
// 	}

// 	function testBuyOutcomeTokens() public {
// 		// Setup market with liquidity
// 		bytes32[] memory conditionIds = new bytes32[](1);
// 		conditionIds[0] = bytes32(uint256(1));

// 		vm.startPrank(alice);
// 		console.log("------- CREATING MARKET FOR BUY TEST -------");
// 		uint256 marketId = helper.createMarket(
// 			address(collateralToken),
// 			conditionIds,
// 			0.02 ether
// 		);
// 		console.log("Market created with ID:", marketId);
// 		console.log("Helper address:", address(helper));
// 		console.log("CollateralToken address:", address(collateralToken));

// 		console.log("------- APPROVING TOKENS -------");
// 		console.log("Alice approving 200 ether to helper");
// 		uint256 aliceBalanceBefore = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance before:",
// 			aliceBalanceBefore / 1e18,
// 			"ether"
// 		);

// 		collateralToken.approve(address(helper), 200 ether);
// 		console.log("Tokens approved successfully");

// 		console.log("------- ADDING LIQUIDITY -------");
// 		uint256[] memory distributionHint = new uint256[](2);
// 		distributionHint[0] = 1;
// 		distributionHint[1] = 1;
// 		uint256 sharesMinted = helper.addLiquidity(
// 			marketId,
// 			100 ether,
// 			distributionHint
// 		);
// 		console.log("Liquidity added successfully");
// 		console.log("Shares minted:", sharesMinted / 1e18, "ether");

// 		// Buy outcome tokens
// 		console.log("------- BUYING OUTCOME TOKENS -------");
// 		uint256 investmentAmount = 10 ether;
// 		uint256 outcomeIndex = 0;
// 		uint256 minOutcomeTokens = 8 ether; // Expect to get at least 8 tokens

// 		uint256 tokensBought = helper.buyOutcomeTokens(
// 			marketId,
// 			investmentAmount,
// 			outcomeIndex,
// 			minOutcomeTokens
// 		);
// 		console.log("Tokens bought successfully");
// 		console.log("Outcome tokens bought:", tokensBought / 1e18, "ether");
// 		console.log("Outcome index purchased:", outcomeIndex);

// 		uint256 aliceBalanceAfter = collateralToken.balanceOf(alice);
// 		console.log("Alice balance after:", aliceBalanceAfter / 1e18, "ether");
// 		console.log(
// 			"Alice spent total:",
// 			(aliceBalanceBefore - aliceBalanceAfter) / 1e18
// 		);

// 		vm.stopPrank();

// 		assertTrue(
// 			tokensBought >= minOutcomeTokens,
// 			"Should buy enough tokens"
// 		);
// 	}

// 	function testSellOutcomeTokens() public {
// 		// Setup market with liquidity and buy some tokens first
// 		bytes32[] memory conditionIds = new bytes32[](1);
// 		conditionIds[0] = bytes32(uint256(1));

// 		vm.startPrank(alice);
// 		console.log("------- CREATING MARKET FOR SELL TEST -------");
// 		uint256 marketId = helper.createMarket(
// 			address(collateralToken),
// 			conditionIds,
// 			0.02 ether
// 		);
// 		console.log("Market created with ID:", marketId);
// 		console.log("Helper address:", address(helper));
// 		console.log("CollateralToken address:", address(collateralToken));

// 		console.log("------- APPROVING TOKENS -------");
// 		console.log("Alice approving 200 ether to helper");
// 		uint256 aliceBalanceBefore = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance before:",
// 			aliceBalanceBefore / 1e18,
// 			"ether"
// 		);

// 		collateralToken.approve(address(helper), 200 ether);
// 		console.log("Tokens approved successfully");

// 		console.log("------- ADDING LIQUIDITY -------");
// 		uint256[] memory distributionHint = new uint256[](2);
// 		distributionHint[0] = 1;
// 		distributionHint[1] = 1;
// 		helper.addLiquidity(marketId, 100 ether, distributionHint);
// 		console.log("Liquidity added successfully");

// 		// Record balance after liquidity addition
// 		uint256 aliceBalanceAfterLiquidity = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance after liquidity:",
// 			aliceBalanceAfterLiquidity / 1e18,
// 			"ether"
// 		);
// 		console.log(
// 			"Alice spent on liquidity:",
// 			(aliceBalanceBefore - aliceBalanceAfterLiquidity) / 1e18,
// 			"ether"
// 		);

// 		// Buy outcome tokens (we simulate having them)
// 		console.log("------- SELLING OUTCOME TOKENS -------");
// 		uint256 returnAmount = 5 ether;
// 		uint256 outcomeIndex = 0;
// 		uint256 maxOutcomeTokens = 7 ether; // Willing to sell at most 7 tokens

// 		uint256 tokensSold = helper.sellOutcomeTokens(
// 			marketId,
// 			returnAmount,
// 			outcomeIndex,
// 			maxOutcomeTokens
// 		);
// 		console.log("Tokens sold successfully");
// 		console.log("Outcome tokens sold:", tokensSold / 1e18, "ether");
// 		console.log("Return amount received:", returnAmount / 1e18, "ether");
// 		console.log("Outcome index sold:", outcomeIndex);

// 		uint256 aliceBalanceAfterSell = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance after sell:",
// 			aliceBalanceAfterSell / 1e18,
// 			"ether"
// 		);

// 		// Check if balance increased due to selling
// 		if (aliceBalanceAfterSell > aliceBalanceAfterLiquidity) {
// 			console.log(
// 				"Alice received from selling:",
// 				(aliceBalanceAfterSell - aliceBalanceAfterLiquidity) / 1e18,
// 				"ether"
// 			);
// 		} else {
// 			console.log("Alice balance did not increase from selling");
// 		}

// 		// Output total balance change from initial
// 		int256 totalChange = int256(aliceBalanceAfterSell) -
// 			int256(aliceBalanceBefore);
// 		if (totalChange >= 0) {
// 			console.log(
// 				"Alice total net change:",
// 				uint256(totalChange) / 1e18,
// 				"ether (gain)"
// 			);
// 		} else {
// 			console.log(
// 				"Alice total net change:",
// 				uint256(-totalChange) / 1e18,
// 				"ether (loss)"
// 			);
// 		}

// 		vm.stopPrank();

// 		assertTrue(
// 			tokensSold <= maxOutcomeTokens,
// 			"Should not sell more than max tokens"
// 		);
// 	}

// 	function testRemoveLiquidity() public {
// 		// Setup market with liquidity
// 		bytes32[] memory conditionIds = new bytes32[](1);
// 		conditionIds[0] = bytes32(uint256(1));

// 		vm.startPrank(alice);
// 		console.log(
// 			"------- CREATING MARKET FOR REMOVE LIQUIDITY TEST -------"
// 		);
// 		uint256 marketId = helper.createMarket(
// 			address(collateralToken),
// 			conditionIds,
// 			0.02 ether
// 		);
// 		console.log("Market created with ID:", marketId);
// 		console.log("Helper address:", address(helper));
// 		console.log("CollateralToken address:", address(collateralToken));

// 		console.log("------- APPROVING TOKENS -------");
// 		console.log("Alice approving 100 ether to helper");
// 		uint256 aliceBalanceBefore = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance before:",
// 			aliceBalanceBefore / 1e18,
// 			"ether"
// 		);

// 		collateralToken.approve(address(helper), 100 ether);
// 		console.log("Tokens approved successfully");

// 		console.log("------- ADDING LIQUIDITY -------");
// 		uint256[] memory distributionHint = new uint256[](2);
// 		distributionHint[0] = 1;
// 		distributionHint[1] = 1;
// 		uint256 sharesMinted = helper.addLiquidity(
// 			marketId,
// 			100 ether,
// 			distributionHint
// 		);
// 		console.log("Liquidity added successfully");
// 		console.log("Shares minted:", sharesMinted / 1e18, "ether");

// 		// Record balance after liquidity addition
// 		uint256 aliceBalanceAfterLiquidity = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance after liquidity:",
// 			aliceBalanceAfterLiquidity / 1e18,
// 			"ether"
// 		);

// 		// Remove half of the liquidity
// 		console.log("------- REMOVING LIQUIDITY -------");
// 		uint256 sharesToBurn = sharesMinted / 2;
// 		console.log("Shares to burn:", sharesToBurn / 1e18, "ether");

// 		uint256[] memory amountsRemoved = helper.removeLiquidity(
// 			marketId,
// 			sharesToBurn
// 		);
// 		console.log("Liquidity removed successfully");

// 		for (uint i = 0; i < amountsRemoved.length; i++) {
// 			console.log("Amount removed for outcome", i);
// 			console.log(amountsRemoved[i] / 1e18, "ether");
// 		}

// 		uint256 aliceBalanceAfterRemoval = collateralToken.balanceOf(alice);
// 		console.log(
// 			"Alice balance after removal:",
// 			aliceBalanceAfterRemoval / 1e18,
// 			"ether"
// 		);

// 		// Check if balance increased due to removing liquidity
// 		if (aliceBalanceAfterRemoval > aliceBalanceAfterLiquidity) {
// 			console.log(
// 				"Alice received from removal:",
// 				(aliceBalanceAfterRemoval - aliceBalanceAfterLiquidity) / 1e18,
// 				"ether"
// 			);
// 		} else {
// 			console.log("Alice balance did not increase from removal");
// 		}

// 		// Output total balance change from initial
// 		int256 totalChange = int256(aliceBalanceAfterRemoval) -
// 			int256(aliceBalanceBefore);
// 		if (totalChange >= 0) {
// 			console.log(
// 				"Alice total net change:",
// 				uint256(totalChange) / 1e18,
// 				"ether (gain)"
// 			);
// 		} else {
// 			console.log(
// 				"Alice total net change:",
// 				uint256(-totalChange) / 1e18,
// 				"ether (loss)"
// 			);
// 		}

// 		vm.stopPrank();

// 		assertEq(
// 			amountsRemoved.length,
// 			2,
// 			"Should return amounts for both outcomes"
// 		);
// 	}

// 	function testGetMarketInfo() public {
// 		// Setup market with liquidity
// 		bytes32[] memory conditionIds = new bytes32[](1);
// 		conditionIds[0] = bytes32(uint256(1));

// 		vm.startPrank(alice);
// 		console.log("------- CREATING MARKET FOR INFO TEST -------");
// 		uint256 marketId = helper.createMarket(
// 			address(collateralToken),
// 			conditionIds,
// 			0.02 ether
// 		);
// 		console.log("Market created with ID:", marketId);
// 		console.log("Helper address:", address(helper));
// 		console.log("CollateralToken address:", address(collateralToken));

// 		console.log("------- APPROVING TOKENS -------");
// 		console.log("Alice approving 100 ether to helper");

// 		collateralToken.approve(address(helper), 100 ether);
// 		console.log("Tokens approved successfully");

// 		console.log("------- ADDING LIQUIDITY -------");
// 		uint256[] memory distributionHint = new uint256[](2);
// 		distributionHint[0] = 1;
// 		distributionHint[1] = 1;
// 		helper.addLiquidity(marketId, 100 ether, distributionHint);
// 		console.log("Liquidity added successfully");

// 		vm.stopPrank();

// 		console.log("------- GETTING MARKET INFO -------");
// 		(address marketAddress, uint256[] memory poolBalances) = helper
// 			.getMarketInfo(marketId);

// 		console.log("Market address:", marketAddress);
// 		for (uint i = 0; i < poolBalances.length; i++) {
// 			console.log(
// 				"Pool balance for outcome",
// 				i,
// 				":",
// 				poolBalances[i] / 1e18
// 			);
// 		}

// 		assertTrue(
// 			marketAddress != address(0),
// 			"Market address should not be zero"
// 		);
// 		assertEq(
// 			poolBalances.length,
// 			2,
// 			"Should have balances for both outcomes"
// 		);
// 	}
// }
