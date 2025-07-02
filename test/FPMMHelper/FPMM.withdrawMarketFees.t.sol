// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract WithdrawMarketFeesTest is Test {
	FPMMHelper fpmmHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.prank(owner);
		FPMMHelper impl = new FPMMHelper();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmHelper = FPMMHelper(address(proxy));

		deal(
			collateralToken,
			address(fpmmHelper),
			1000000000000000000 * 10 ** 6
		); // 1,000,000 USDC
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.prank(owner);
		vm.expectRevert(IFPMMHelper.MarketDoesNotExist.selector);
		fpmmHelper.withdrawMarketFees(invalidMarketId);
	}
}
