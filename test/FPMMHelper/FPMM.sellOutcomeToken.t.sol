pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
contract SellOutcomeTokensTest is Test {
	FPMMHelper fPMMHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	uint256 returnAmount = 10000000;
	uint256 outcomeIndex = 1;
	uint256 maxOutcomeTokensToSell = 1;

	function setUp() public {
		vm.createSelectFork(vm.envString("ETHEREUM_RPC_URL"));
		vm.prank(owner);
		fPMMHelper = new FPMMHelper(factory, conditionalTokens);

		deal(
			collateralToken,
			address(fPMMHelper),
			1000000000000000000 * 10 ** 6
		); // 1,000,000 USDC
	}

	function createMarket()
		public
		returns (uint256 marketId, address marketAddress)
	{
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
		uint256 outComeSlots = 2;
		address oracle = owner;

		vm.prank(owner);
		uint256 marketId = fPMMHelper.createMarket(
			collateralToken,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		address marketAddress = fPMMHelper.getMarketAddress(marketId);

		return (marketId, marketAddress);
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.expectRevert(IFPMMHelper.MarketDoesNotExist.selector);
		fPMMHelper.sellOutcomeTokens(
			invalidMarketId,
			returnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell
		);
	}

	function test_revertIf_returnZeroAmount() public {
		(uint256 marketId, ) = createMarket();

		uint256 invalidReturnAmount = 0;

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fPMMHelper.sellOutcomeTokens(
			marketId,
			invalidReturnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell
		);
	}
}
