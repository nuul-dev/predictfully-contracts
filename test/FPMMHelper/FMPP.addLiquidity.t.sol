pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";

contract FPMMCreateMarketTest is Test {
	FPMMHelper fPMMHelper;
	address owner = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
	address collateralToken = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
	address factory = 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9;
	address conditionalTokens = 0x5FbDB2315678afecb367f032d93F642f64180aa3;

	function setUp() public {
		vm.createSelectFork(vm.envString("ETHEREUM_RPC_URL"));
		vm.prank(owner);
		fPMMHelper = new FPMMHelper(factory, conditionalTokens);
	}

	function test_addLiquidity() public {
		(uint256 marketId, address marketAddress) = createMarket();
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
}
