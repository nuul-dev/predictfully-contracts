pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";

contract AddLiquidityTest is Test {
	FPMMHelper fPMMHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	uint256 fundingAmount = 1000000000000000000;

	function setUp() public {
		vm.createSelectFork(vm.envString("ETHEREUM_RPC_URL"));
		vm.prank(owner);
		fPMMHelper = new FPMMHelper(factory, conditionalTokens);
	}

	function test_addLiquidity() public {
		(uint256 marketId, address marketAddress) = createMarket();

		uint256[] memory distributionHint = new uint256[](2);

		distributionHint[0] = 50;
		distributionHint[1] = 50;

		deal(collateralToken, address(fPMMHelper), fundingAmount);

		uint256 balanceContract = IERC20(collateralToken).balanceOf(
			address(fPMMHelper)
		);
		console.log("Balance contract before funding:", balanceContract);

		vm.prank(owner);
		uint256 sharesMinted = fPMMHelper.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint
		);

		console.log("Shares minted:", sharesMinted);

		uint256 balanceContractAfter = IERC20(collateralToken).balanceOf(
			address(fPMMHelper)
		);

		uint256 marketBalance = IERC20(collateralToken).balanceOf(
			marketAddress
		);

		uint256[] memory poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();

		console.log("Pool balances:", poolBalances[0]);

		console.log("Balance contract after funding:", balanceContractAfter);
		console.log("Market balance:", marketBalance);

		assertFalse(sharesMinted == 0);
		// assertGt(marketBalance, 0);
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

	function test_revertIf_fundingZeroAmount() public {
		(uint256 marketId, address marketAddress) = createMarket();

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 50;

		uint256 invalidFundingAmount = 0;

		IERC20(collateralToken).balanceOf(owner);

		vm.prank(owner);

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fPMMHelper.addLiquidity(
			marketId,
			invalidFundingAmount,
			distributionHint
		);
	}

	function test_revertIf_invalidDistributionHintSum() public {
		(uint256 marketId, address marketAddress) = createMarket();

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 60;

		IERC20(collateralToken).balanceOf(owner);

		vm.expectRevert(IFPMMHelper.InvalidDistributionHintSum.selector);
		fPMMHelper.addLiquidity(marketId, fundingAmount, distributionHint);
	}

	function test_revertIf_InvalidDistributionHintLength() public {
		(uint256 marketId, address marketAddress) = createMarket();

		uint256[] memory distributionHint = new uint256[](3);
		distributionHint[0] = 50;
		distributionHint[1] = 50;
		distributionHint[2] = 0;

		IERC20(collateralToken).balanceOf(owner);

		vm.expectRevert(IFPMMHelper.InvalidDistributionHintLength.selector);
		fPMMHelper.addLiquidity(marketId, fundingAmount, distributionHint);
	}
}
