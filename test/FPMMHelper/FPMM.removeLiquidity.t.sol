// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract RemoveLiquidityTest is Test {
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
	}

	function test_removeLiquidity() public {
		uint256 marketId = createMarket("Will lalala lalale?");
		uint256 sharesMinted = addLiquidity(marketId, owner);

		console.log("Shares minted:", sharesMinted);
		console.log("Market ID:", marketId);
		vm.prank(owner);
		fpmmHelper.removeLiquidity(marketId, sharesMinted);
	}

	function test_revertIf_invalidSharesToBurn() public {
		uint256 invalidSharesToBurn = 0;

		uint256 marketId = createMarket("Will lalala lalale?");

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fpmmHelper.removeLiquidity(marketId, invalidSharesToBurn);
	}

	function createMarket(
		string memory question
	) public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(abi.encodePacked(address(0), question));
		uint256 outComeSlots = 2;
		address oracle = owner;

		vm.prank(owner);
		marketId = fpmmHelper.createMarket(
			collateralToken,
			0,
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

		vm.startPrank(provider);
		deal(collateralToken, provider, 1000000000000000000 * 10 ** 6); // 1,000,000 USDC
		IERC20(collateralToken).approve(address(fpmmHelper), fundingAmount);
		sharesMinted = fpmmHelper.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint,
			collateralToken
		);
		vm.stopPrank();
	}
}
