pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../../src/FPMMHelper.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract SellOutcomeTokensTest is Test {
	FPMMHelper fpmmHelper;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;

	uint256 returnAmount = 10000000;
	uint256 outcomeIndex = 1;
	uint256 maxOutcomeTokensToSell = 100000000;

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

	function test_sellOutcomeToken() public {
		uint256 marketId = _createMarket();
		uint256 tokensBought = _buyOutcomeTokens(marketId);
		address marketAddress = fpmmHelper.getMarketAddress(marketId);

		uint256[] memory poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceBefore = poolBalances[outcomeIndex];

		vm.prank(owner);
		uint256 tokenSold = fpmmHelper.sellOutcomeTokens(
			marketId,
			returnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell,
			collateralToken
		);

		poolBalances = IFixedProductMarketMaker(marketAddress)
			.getPoolBalances();
		uint256 balanceAfter = poolBalances[outcomeIndex];

		console.log("balanceBefore", balanceBefore);
		console.log("balanceAfter", balanceAfter);

		assertTrue(tokenSold > 0);
	}

	function test_revertIf_MarketDoesNotExist() public {
		uint256 invalidMarketId = 12;

		vm.expectRevert(IFPMMHelper.MarketDoesNotExist.selector);
		fpmmHelper.sellOutcomeTokens(
			invalidMarketId,
			returnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell,
			collateralToken
		);
	}

	function test_revertIf_returnZeroAmount() public {
		uint256 marketId = _createMarket();

		uint256 invalidReturnAmount = 0;

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fpmmHelper.sellOutcomeTokens(
			marketId,
			invalidReturnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell,
			collateralToken
		);
	}

	function _createMarket() internal returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(0), "Will test testing test")
		);
		uint256 outComeSlots = 2;
		address oracle = owner;

		vm.prank(owner);
		uint256 marketId = fpmmHelper.createMarket(
			collateralToken,
			0,
			fee,
			oracle,
			questionId,
			outComeSlots
		);

		return marketId;
	}

	function _addLiquidity(
		uint256 marketId,
		address provider
	) internal returns (uint256 sharesMinted) {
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

	function _buyOutcomeTokens(
		uint256 marketId
	) internal returns (uint256 tokensBought) {
		uint256 sharesMinted = _addLiquidity(marketId, owner);

		uint256 investmentAmount = 100000000; // 100 USDC
		uint256 minOutcomeTokensToBuy = 1; // Minimal acceptable amount

		deal(collateralToken, owner, investmentAmount);

		vm.prank(owner);
		IERC20(collateralToken).approve(address(fpmmHelper), investmentAmount);

		// Also approve ERC1155 tokens for selling later
		vm.prank(owner);
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmHelper),
			true
		);

		vm.prank(owner);
		uint256 tokensBought = fpmmHelper.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
	}
}
