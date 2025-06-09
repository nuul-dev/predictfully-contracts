pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";

contract RemoveLiquidityTest is Test {
	FPMMHelper fPMMHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	function setUp() public {
		vm.createSelectFork(vm.envString("ETHEREUM_RPC_URL"));
		vm.prank(owner);
		fPMMHelper = new FPMMHelper(factory, conditionalTokens);
	}

	function test_removeLiquidity() public {
		uint256 marketId = createMarket("Will lalala lalale?");
		uint256 sharesMinted = addLiquidity(marketId, owner);

		console.log("Shares minted:", sharesMinted);
		console.log("Market ID:", marketId);
		vm.prank(owner);
		fPMMHelper.removeLiquidity(marketId, sharesMinted);
	}

	function test_revertIf_invalidSharesToBurn() public {
		uint256 invalidSharesToBurn = 0;

		uint256 marketId = createMarket("Will lalala lalale?");

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fPMMHelper.removeLiquidity(marketId, invalidSharesToBurn);
	}

	function createMarket(
		string memory question
	) public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(abi.encodePacked(address(0), question));
		uint256 outComeSlots = 2;
		address oracle = owner;

		vm.prank(owner);
		marketId = fPMMHelper.createMarket(
			collateralToken,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		return marketId;
	}

	function addLiquidity(
		uint256 marketId,
		address provider
	) public returns (uint256 sharesMinted) {
		uint256 fundingAmount = 1000000000000000000;
		uint256[] memory distributionHint = new uint256[](2);

		distributionHint[0] = 50;
		distributionHint[1] = 50;

		deal(
			collateralToken,
			address(fPMMHelper),
			1000000000000000000 * 10 ** 6
		); // 1,000,000 USDC

		vm.prank(provider);
		sharesMinted = fPMMHelper.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint
		);
	}
}
