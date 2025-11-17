// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {Test} from "forge-std/Test.sol";

import {DevConfig} from "test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {FPMMRouterV2} from "src/FPMMRouterV2.sol";
import {RouterHarness} from "test/Harnesses/RouterHarness.sol";
import {BaseSetUp} from "test/BaseSetUp.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

contract RouterSetUp is BaseSetUp {
	FPMMRouterV2 fpmmRouter;

	uint256 fee = 500;
	uint256 optionsAmount = 2;
	uint256 fundingAmount = 1e18;
	uint256 minSharesToBuy = 1;
	uint256 sharesToSell = 1e18;
	uint256 marketAmount = 2;

	uint256 invalidMarketID = 9999;
	uint256 invalidOptionID = 999;

	function setUp() public virtual override {
		super.setUp();

		vm.startPrank(OWNER);

		FPMMRouterV2 routerImpl = new FPMMRouterV2();
		bytes memory data = abi.encodeWithSelector(
			FPMMRouterV2.initialize.selector,
			OWNER,
			address(addressesProvider)
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(routerImpl), data);
		fpmmRouter = FPMMRouterV2(address(proxy));

		_configurePermissions();

		deal(COLLATERAL_TOKEN, address(fpmmRouter), fundingAmount);

		whitelist.addToWhitelist(address(fpmmRouter));

		vm.stopPrank();

		deal(COLLATERAL_TOKEN, address(fpmmRouter), 1000000000000000000 * 10 ** 6);

		_setLabels();
	}

	function _configurePermissions() internal virtual {
		IERC20(COLLATERAL_TOKEN).approve(address(fpmmRouter), type(uint256).max);

		IConditionalTokens(CONDITIONAL_TOKENS).setApprovalForAll(address(fpmmRouter), true);
		IConditionalTokens(CONDITIONAL_TOKENS).setApprovalForAll(address(CONDITIONAL_TOKENS), true);
	}

	function _createMarket(
		uint256 funding
	) public virtual returns (uint256 marketID, IFixedProductMarketMaker fpmm) {
		vm.startPrank(OWNER);
		if (funding > 0) {
			IERC20(COLLATERAL_TOKEN).approve(address(fpmmRouter), funding);
		}

		(marketID, ) = fpmmRouter.createMarket(COLLATERAL_TOKEN, funding, fee, optionsAmount, "");
		fpmm = fpmmRouter.getFPMM(marketID);
		vm.stopPrank();
	}

	function _buyOutcomeTokens(
		uint256 marketID,
		address buyer,
		uint256 _optionID
	) internal virtual returns (uint256 outcomeTokensBought) {
		vm.prank(OWNER);
		outcomeTokensBought = fpmmRouter.buyShares(
			marketID,
			fundingAmount / 2,
			_optionID,
			minSharesToBuy,
			buyer
		);
	}

	function _addLiquidity(
		uint256 marketID,
		address provider
	) internal virtual returns (uint256 sharesMinted) {
		uint256[] memory distributionHint = _getDistributionHint(false);

		deal(COLLATERAL_TOKEN, provider, fundingAmount);

		vm.startPrank(provider);
		IERC20(COLLATERAL_TOKEN).approve(address(fpmmRouter), fundingAmount);

		sharesMinted = fpmmRouter.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			COLLATERAL_TOKEN
		);
		vm.stopPrank();
	}

	function _depositInVault(address depositor, uint256 _amount) internal virtual {
		deal(COLLATERAL_TOKEN, depositor, _amount);

		vm.startPrank(depositor);

		IERC20(COLLATERAL_TOKEN).approve(address(vault), type(uint256).max);
		vault.deposit(_amount, COLLATERAL_TOKEN);

		vm.stopPrank();

		vm.prank(address(vault));
		IConditionalTokens(CONDITIONAL_TOKENS).setApprovalForAll(address(fpmmRouter), true);
	}

	function _getDistributionHint(
		bool invalidLength
	) internal pure virtual returns (uint256[] memory distributionHint) {
		if (invalidLength) {
			distributionHint = new uint256[](3);

			distributionHint[0] = 50;
			distributionHint[1] = 50;
			distributionHint[2] = 0;

			return distributionHint;
		}
		distributionHint = new uint256[](2);

		distributionHint[0] = 50;
		distributionHint[1] = 50;

		return distributionHint;
	}

	function _getQuestionID(uint256 marketID) internal pure returns (bytes32 questionID) {
		questionID = UtilsLib.hashUint256(marketID);
	}

	function _setLabels() internal virtual override {
		vm.label(COLLATERAL_TOKEN, "CollateralToken");
		vm.label(address(fpmmRouter), "fpmmRouter");

		super._setLabels();
	}
}
