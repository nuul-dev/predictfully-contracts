pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
contract WithdrawMarketFeesTest is Test {
	FPMMHelper fPMMHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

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

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.prank(owner);
		vm.expectRevert(IFPMMHelper.MarketDoesNotExist.selector);
		fPMMHelper.withdrawMarketFees(invalidMarketId);
	}
}
