// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract isMarketClosedTest is Test {
	FPMMRouter fpmmRouter;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.prank(owner);
		FPMMRouter impl = new FPMMRouter();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 999;

		vm.expectRevert(IFPMMRouter.MarketDoesNotExist.selector);
		fpmmRouter.isMarketClosed(invalidMarketId);
	}

	function test_isMarketClosed_ReturnsFalseForNewMarket() public {
		uint256 marketId = _createMarket();
		address marketAddress = fpmmRouter.getMarketAddress(marketId);

		// Mock conditionIds() to return a valid condition ID array
		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = keccak256("test_condition");

		vm.mockCall(
			marketAddress,
			abi.encodeWithSignature("conditionIds()"),
			abi.encode(conditionIds)
		);

		// Mock the conditional tokens payoutNumerators to return empty (unresolved)
		uint256[] memory emptyPayouts = new uint256[](0);
		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"payoutNumerators(bytes32)",
				conditionIds[0]
			),
			abi.encode(emptyPayouts)
		);

		bool isResolved = fpmmRouter.isMarketClosed(marketId);
		(marketId);
		assertFalse(isResolved, "New market condition should not be resolved");
	}

	function test_isMarketClosed_ReturnsTrueForResolvedMarket() public {
		uint256 marketId = _createMarket();

		// Get the actual condition ID that was created for this market
		// We can derive it from the market creation parameters
		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), "Will test pass?")
		);
		bytes32 actualConditionId = IConditionalTokens(conditionalTokens)
			.getConditionId(
				owner, // oracle
				questionId,
				2 // outcomeSlotCount
			);

		// Mock the conditional tokens payoutNumerators to return resolved payouts
		uint256[] memory resolvedPayouts = new uint256[](2);
		resolvedPayouts[0] = 1;
		resolvedPayouts[1] = 0;
		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"payoutNumerators(bytes32)",
				actualConditionId
			),
			abi.encode(resolvedPayouts)
		);

		// Mock payoutDenominator to return non-zero value (indicating resolved condition)
		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"payoutDenominator(bytes32)",
				actualConditionId
			),
			abi.encode(uint256(1)) // Non-zero denominator means resolved
		);

		bool isResolved = fpmmRouter.isMarketClosed(marketId);
		(marketId);
		assertTrue(isResolved, "Resolved market condition should return true");
	}

	function test_isMarketClosed_ConsistentResults() public {
		uint256 marketId = _createMarket();
		address marketAddress = fpmmRouter.getMarketAddress(marketId);

		// Mock conditionIds() to return a valid condition ID array
		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = keccak256("test_condition");

		vm.mockCall(
			marketAddress,
			abi.encodeWithSignature("conditionIds()"),
			abi.encode(conditionIds)
		);

		// Mock the conditional tokens payoutNumerators to return empty (unresolved)
		uint256[] memory emptyPayouts = new uint256[](0);
		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"payoutNumerators(bytes32)",
				conditionIds[0]
			),
			abi.encode(emptyPayouts)
		);

		bool firstCall = fpmmRouter.isMarketClosed(marketId);
		(marketId);
		bool secondCall = fpmmRouter.isMarketClosed(marketId);
		(marketId);

		assertEq(
			firstCall,
			secondCall,
			"Multiple calls should return same result"
		);
		assertFalse(firstCall, "Unresolved market should return false");
	}

	function test_isMarketClosed_MultipleConditions() public {
		uint256 marketId = _createMarket();
		address marketAddress = fpmmRouter.getMarketAddress(marketId);

		// Mock conditionIds() to return multiple condition IDs
		bytes32[] memory conditionIds = new bytes32[](2);
		conditionIds[0] = keccak256("test_condition_1");
		conditionIds[1] = keccak256("test_condition_2");

		vm.mockCall(
			marketAddress,
			abi.encodeWithSignature("conditionIds()"),
			abi.encode(conditionIds)
		);

		// Mock first condition as resolved
		uint256[] memory resolvedPayouts = new uint256[](2);
		resolvedPayouts[0] = 1;
		resolvedPayouts[1] = 0;
		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"payoutNumerators(bytes32)",
				conditionIds[0]
			),
			abi.encode(resolvedPayouts)
		);

		// Mock second condition as unresolved
		uint256[] memory emptyPayouts = new uint256[](0);
		vm.mockCall(
			conditionalTokens,
			abi.encodeWithSignature(
				"payoutNumerators(bytes32)",
				conditionIds[1]
			),
			abi.encode(emptyPayouts)
		);

		bool isResolved = fpmmRouter.isMarketClosed(marketId);
		(marketId);
		assertFalse(
			isResolved,
			"Market with unresolved conditions should return false"
		);
	}

	function test_isMarketClosed() public {
		// Create market with specific parameters for integration test
		bytes32 questionId = keccak256("Integration test question");
		uint256 outcomeSlotCount = 2;
		address oracle = owner; // Owner will act as oracle

		vm.prank(owner);
		uint256 marketId = fpmmRouter.createMarket(
			collateralToken,
			0, // No initial liquidity
			500, // 5% fee
			oracle,
			questionId,
			outcomeSlotCount
		);

		// Initially, condition should not be resolved
		bool isResolvedBefore = fpmmRouter.isMarketClosed(marketId);
		(marketId);
		assertFalse(
			isResolvedBefore,
			"Condition should not be resolved initially"
		);

		// Resolve the condition through oracle
		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1; // Outcome 0 wins
		payouts[1] = 0; // Outcome 1 loses

		vm.prank(oracle);
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionId,
			payouts
		);

		// Now condition should be resolved
		bool isResolvedAfter = fpmmRouter.isMarketClosed(marketId);
		(marketId);
		assertTrue(
			isResolvedAfter,
			"Condition should be resolved after oracle report"
		);
	}

	function test_isMarketClosed_IntegrationWithPartialResolution() public {
		// Create market with specific parameters
		bytes32 questionId = keccak256("Partial resolution test");
		uint256 outcomeSlotCount = 3;
		address oracle = owner;

		vm.prank(owner);
		uint256 marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			500,
			oracle,
			questionId,
			outcomeSlotCount
		);

		// Initially not resolved
		assertFalse(
			fpmmRouter.isMarketClosed(marketId),
			"Should not be resolved initially"
		);

		// Resolve with partial payout (some outcomes win)
		uint256[] memory payouts = new uint256[](3);
		payouts[0] = 50; // Outcome 0 gets 50%
		payouts[1] = 30; // Outcome 1 gets 30%
		payouts[2] = 20; // Outcome 2 gets 20%

		vm.prank(oracle);
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionId,
			payouts
		);

		// Should be resolved now
		assertTrue(
			fpmmRouter.isMarketClosed(marketId),
			"Should be resolved after partial payout"
		);
	}

	function test_isMarketClosed_IntegrationWithInvalidOracle() public {
		// Create market with owner as oracle
		bytes32 questionId = keccak256("Invalid oracle test");
		uint256 outcomeSlotCount = 2;
		address oracle = owner;

		vm.prank(owner);
		uint256 marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			500,
			oracle,
			questionId,
			outcomeSlotCount
		);

		// Try to resolve from different address (not the oracle)
		address wrongOracle = address(0x123);
		uint256[] memory payouts = new uint256[](2);
		payouts[0] = 1;
		payouts[1] = 0;

		vm.prank(wrongOracle);
		vm.expectRevert("condition not prepared or found");
		IConditionalTokens(conditionalTokens).reportPayouts(
			questionId,
			payouts
		);

		// Condition should still not be resolved
		assertFalse(
			fpmmRouter.isMarketClosed(marketId),
			"Should not be resolved with wrong oracle"
		);
	}

	function _createMarket() internal returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), "Will test pass?")
		);
		uint256 outComeSlots = 2;
		address oracle = owner;

		vm.prank(owner);
		marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		return marketId;
	}
}
