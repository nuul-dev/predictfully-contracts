// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.27;

import {Test} from "forge-std/Test.sol";

import {DevConfig} from "test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {IERC1155} from "openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// import {routerHarnessV2} from "src/routerHarnessV2.sol";
import {Whitelist} from "helpers/src/Whitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {RouterHarness} from "test/Harnesses/RouterHarness.sol";

import {RouterSetUp} from "test/FPMMRouterV2/RouterSetUp.sol";

contract RouterHarnessSetUp is RouterSetUp {
	RouterHarness routerHarness;

	function setUp() public override {
		super.setUp();

		vm.startPrank(OWNER);

		RouterHarness implHarness = new RouterHarness();
		bytes memory dataHarness = abi.encodeWithSelector(
			RouterHarness.initializeForTest.selector,
			OWNER,
			address(addressesProvider)
		);
		ERC1967Proxy proxyHarness = new ERC1967Proxy(address(implHarness), dataHarness);
		routerHarness = RouterHarness(address(proxyHarness));

		_configurePermissions();

		deal(COLLATERAL_TOKEN, address(routerHarness), fundingAmount);

		whitelist.addToWhitelist(address(routerHarness));

		vm.stopPrank();

		_setLabels();
	}

	function _configurePermissions() internal override {
		IConditionalTokens(CONDITIONAL_TOKENS).setApprovalForAll(address(routerHarness), true);
		IConditionalTokens(CONDITIONAL_TOKENS).setApprovalForAll(address(CONDITIONAL_TOKENS), true);
	}

	function _createMarket(
		uint256 funding
	) public override returns (uint256 marketID, IFixedProductMarketMaker fpmm) {
		vm.startPrank(OWNER);

		if (funding > 0) {
			IERC20(COLLATERAL_TOKEN).approve(address(routerHarness), funding);
		}

		(marketID, ) = routerHarness.createMarket(
			COLLATERAL_TOKEN,
			funding,
			fee,
			optionsAmount,
			""
		);
		fpmm = routerHarness.getFPMM(marketID);

		vm.stopPrank();
	}

	function _depositInVault(address depositor, uint256 _amount) internal override {
		deal(COLLATERAL_TOKEN, depositor, _amount);

		vm.startPrank(depositor);

		IERC20(COLLATERAL_TOKEN).approve(address(vault), type(uint256).max);
		vault.deposit(_amount, COLLATERAL_TOKEN);

		vm.stopPrank();

		vm.prank(address(vault));
		IConditionalTokens(CONDITIONAL_TOKENS).setApprovalForAll(address(routerHarness), true);
	}

	function _buyOutcomeTokens(
		uint256 marketID,
		address buyer,
		uint256 _optionID
	) internal override returns (uint256 outcomeTokensBought) {
		vm.prank(OWNER);
		outcomeTokensBought = routerHarness.buyShares(
			marketID,
			fundingAmount,
			_optionID,
			minSharesToBuy,
			buyer
		);
	}

	function _addLiquidity(
		uint256 marketID,
		address provider
	) internal override returns (uint256 sharesMinted) {
		uint256[] memory distributionHint = _getDistributionHint(false);

		deal(COLLATERAL_TOKEN, provider, fundingAmount);

		vm.startPrank(provider);

		IERC20(COLLATERAL_TOKEN).approve(address(routerHarness), fundingAmount);

		sharesMinted = routerHarness.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			COLLATERAL_TOKEN
		);

		vm.stopPrank();
	}

	function _setLabels() internal override {
		super._setLabels();
		vm.label(address(routerHarness), "routerHarness");
	}
}
