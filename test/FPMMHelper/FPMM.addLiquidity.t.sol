pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract AddLiquidityTest is Test {
	FPMMHelper fpmmHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	uint256 fundingAmount = 1000000000000000000;

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startPrank(owner);
		FPMMHelper impl = new FPMMHelper();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmHelper = FPMMHelper(address(proxy));
		vm.stopPrank();
	}

	function test_addLiquidity() public {
		uint256 marketId = createMarket();
		address marketAddress = fpmmHelper.getMarketAddress(marketId);

		uint256[] memory distributionHint = new uint256[](2);

		distributionHint[0] = 50;
		distributionHint[1] = 50;

		deal(collateralToken, address(fpmmHelper), fundingAmount);

		uint256 balanceContract = IERC20(collateralToken).balanceOf(
			address(fpmmHelper)
		);

		vm.prank(owner);
		uint256 sharesMinted = fpmmHelper.addLiquidity(
			marketId,
			fundingAmount,
			distributionHint
		);

		uint256 balanceContractAfter = IERC20(collateralToken).balanceOf(
			address(fpmmHelper)
		);

		uint256[] memory poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();

		assertEq(sharesMinted, fundingAmount);
	}

	function test_revertIf_fundingZeroAmount() public {
		uint256 marketId = createMarket();

		uint256[] memory distributionHint = new uint256[](2);
		distributionHint[0] = 50;
		distributionHint[1] = 50;

		uint256 invalidFundingAmount = 0;

		IERC20(collateralToken).balanceOf(owner);

		vm.prank(owner);

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fpmmHelper.addLiquidity(
			marketId,
			invalidFundingAmount,
			distributionHint
		);
	}

	function test_revertIf_InvalidDistributionHintLength() public {
		uint256 marketId = createMarket();

		uint256[] memory distributionHint = new uint256[](3);
		distributionHint[0] = 50;
		distributionHint[1] = 50;
		distributionHint[2] = 0;

		IERC20(collateralToken).balanceOf(owner);

		vm.expectRevert(IFPMMHelper.InvalidDistributionHintLength.selector);
		fpmmHelper.addLiquidity(marketId, fundingAmount, distributionHint);
	}

	function createMarket() public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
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
}
