 // // SPDX-License-IDentifier: UNLICENSED
// pragma solidity ^0.8.27;

// import {Test} from "forge-std/Test.sol";

// import {DevConfig} from "test/devConfig.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// // import {IERC1155} from "openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// // import {routerHarnessV2} from "src/routerHarnessV2.sol";
// import {Whitelist} from "helpers/src/Whitelist.sol";
// import {IVault} from "src/interfaces/Vault/IVault.sol";
// import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
// import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";

// import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
// import {RouterHarness} from "test/Mocks/RouterHarness.sol";

// import {TestHelper} from "test/FPMMRouterV2/_TestHelper.sol";

// contract HarnessSetUp is TestHelper {
// 	RouterHarness routerHarness;

// 	function setUp() public override {
// 		vm.createSelectFork(DevConfig.RPC_URL);

// 		vm.startPrank(owner);

// 		RouterHarness implHarness = new RouterHarness(
// 			DevConfig.FACTORY,
// 			DevConfig.CONDITIONAL_TOKENS,
// 			DevConfig.POINTS_ADDRESS
// 		);
// 		bytes memory dataHarness = abi.encodeWithSelector(
// 			RouterHarness.initializeForTest.selector,
// 			owner,
// 			address(whitelist),
// 			address(vault),
// 			DevConfig.FACTORY,
// 			DevConfig.CONDITIONAL_TOKENS,
// 			DevConfig.POINTS_ADDRESS
// 		);
// 		ERC1967Proxy proxyHarness = new ERC1967Proxy(address(implHarness), dataHarness);
// 		routerHarness = RouterHarness(address(proxyHarness));

// 		_configureVault();
// 		_configurePermissions();

// 		deal(collateralToken, address(routerHarness), fundingAmount);

// 		whitelist.addToWhitelist(address(routerHarness));

// 		vm.stopPrank();

// 		_setLabels();
// 	}

// 	function _configureVault() internal override {
// 		routerHarness.setVault(address(vault));
// 	}

// 	function _configurePermissions() internal override {
// 		routerHarness.setWhitelistContract(0x0008496E2f6862e4fA69805BfC2a27D267dfeB23);

// 		IConditionalTokens(conditionalTokens).setApprovalForAll(address(routerHarness), true);

// 		IConditionalTokens(conditionalTokens).setApprovalForAll(address(conditionalTokens), true);
// 	}

// 	function _createMarket(
// 		string memory createMarketQuestion,
// 		uint256 funding
// 	) public override returns (uint256 marketID, IFixedProductMarketMaker fpmm) {
// 		bytes32 questionID = keccak256(abi.encodePacked(address(owner), createMarketQuestion));

// 		vm.startPrank(owner);
// 		if (funding > 0) {
// 			IERC20(collateralToken).approve(address(routerHarness), funding);
// 		}

// 		(marketID, ) = routerHarness.createMarket(collateralToken, funding, fee, questionID, outComeSlots);
// 		fpmm = routerHarness.getFPMM(marketID);
// 		vm.stopPrank();
// 	}

// 	function _depositInVault(address depositor, uint256 amount) internal override {
// 		deal(collateralToken, depositor, amount);

// 		vm.startPrank(depositor);

// 		IERC20(collateralToken).approve(address(vault), type(uint256).max);
// 		vault.deposit(amount, collateralToken);

// 		vm.stopPrank();

// 		vm.prank(address(vault));
// 		IConditionalTokens(conditionalTokens).setApprovalForAll(address(routerHarness), true);
// 	}

// 	function _buyOutcomeTokens(
// 		uint256 marketID,
// 		address buyer
// 	) internal override returns (uint256 outcomeTokensBought) {
// 		vm.prank(owner);
// 		outcomeTokensBought = routerHarness.buyOutcomeTokens(
// 			marketID,
// 			fundingAmount,
// 			outcomeIndex,
// 			minOutcomeTokensToBuy,
// 			buyer
// 		);
// 	}

// 	function _setLabels() internal override {
// 		super._setLabels();
// 		vm.label(address(routerHarness), "routerHarness");
// 	}
// }
