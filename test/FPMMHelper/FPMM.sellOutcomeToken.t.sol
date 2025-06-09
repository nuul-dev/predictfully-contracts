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
	uint256 maxOutcomeTokensToSell = 100000000;

	function setUp() public {
		vm.createSelectFork(DevConfig.LOCALHOST_RPC_URL);
		vm.prank(owner);
		fPMMHelper = new FPMMHelper(factory, conditionalTokens);

		deal(
			collateralToken,
			address(fPMMHelper),
			1000000000000000000 * 10 ** 6
		); // 1,000,000 USDC
	}

	function test_sellOutcomeToken() public {
		uint256 marketId = _createMarket();
		uint256 tokensBought = _buyOutcomeTokens(marketId);
		vm.prank(owner);
		fPMMHelper.sellOutcomeTokens(
			marketId,
			returnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell
		);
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
		uint256 marketId = _createMarket();

		uint256 invalidReturnAmount = 0;

		vm.expectRevert(IFPMMHelper.ZeroAmount.selector);
		fPMMHelper.sellOutcomeTokens(
			marketId,
			invalidReturnAmount,
			outcomeIndex,
			maxOutcomeTokensToSell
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
		uint256 marketId = fPMMHelper.createMarket(
			collateralToken,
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

	function _buyOutcomeTokens(
		uint256 marketId
	) internal returns (uint256 tokensBought) {
		uint256 sharesMinted = _addLiquidity(marketId, owner);

		uint256 investmentAmount = 100000000; // 100 USDC
		uint256 outcomeIndex = 0;
		uint256 minOutcomeTokensToBuy = 1; // Minimal acceptable amount

		deal(collateralToken, owner, investmentAmount);

		vm.prank(owner);
		IERC20(collateralToken).approve(address(fPMMHelper), investmentAmount);

		vm.prank(owner);
		uint256 tokensBought = fPMMHelper.buyOutcomeTokens(
			marketId,
			investmentAmount,
			outcomeIndex,
			minOutcomeTokensToBuy
		);
	}
}
