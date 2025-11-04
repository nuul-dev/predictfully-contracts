// SPDX-License-IDentifier: UNLICENSED
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
// import {IERC1155} from "openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import {FPMMRouterV2} from "../../src/FPMMRouterV2.sol";
import {Whitelist} from "lib/helpers/src/Whitelist.sol";
import {IVault} from "../../src/interfaces/external/IVault.sol";
import {IConditionalTokens} from "../../src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMaker} from "../../src/interfaces/external/IFixedProductMarketMaker.sol";

import {IWhitelist} from "lib/helpers/src/interfaces/IWhitelist.sol";
import {RouterHarness} from "test/Mocks/RouterHarness.sol";
contract TestHelper is Test {
	FPMMRouterV2 fpmmRouter;
	RouterHarness routerHarness;
	IWhitelist whitelist = IWhitelist(DevConfig.WHITELIST_ADDRESS);
	IVault vault = IVault(DevConfig.VAULT_ADDRESS);

	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomUser = DevConfig.RANDOM_USER;
	address randomUser1 = makeAddr("randomUser1");

	uint256 fee = 500;
	uint256 outcomeIndex = 0;
	uint256 outComeSlots = 2;
	uint256 fundingAmount = 1e18;
	uint256 minOutcomeTokensToBuy = 1;
	uint256 outcomeTokensToSell = 1e18;

	uint256 invalidMarketID = 9999;
	uint256 invalidOutcomeIndex = 999;
	uint256 zeroAmount = 0;

	string question = "question for createMarket";

	bytes32[] questionIDs = [
		keccak256(abi.encodePacked(address(0), "Will test testing test1")),
		keccak256(abi.encodePacked(address(0), "Will test testing test2")),
		keccak256(abi.encodePacked(address(0), "Will test testing test3"))
	];

	function setUp() public {
		vm.createSelectFork(DevConfig.RPC_URL);

		vm.startPrank(owner);

		FPMMRouterV2 impl = new FPMMRouterV2(
			DevConfig.FACTORY,
			DevConfig.CONDITIONAL_TOKENS,
			DevConfig.POINTS_ADDRESS
		);
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner,
			address(whitelist),
			address(vault)
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouterV2(address(proxy));

		RouterHarness implHarness = new RouterHarness(
			DevConfig.FACTORY,
			DevConfig.CONDITIONAL_TOKENS,
			DevConfig.POINTS_ADDRESS
		);
		bytes memory dataHarness = abi.encodeWithSignature(
			"initialize(address)",
			owner,
			address(whitelist),
			address(vault)
		);
		ERC1967Proxy proxyHarness = new ERC1967Proxy(
			address(implHarness),
			dataHarness
		);
		routerHarness = RouterHarness(address(proxyHarness));

		_configureVault();
		_configurePermissions();

		deal(collateralToken, address(fpmmRouter), fundingAmount);

		whitelist.addToWhitelist(address(fpmmRouter));

		vm.stopPrank();

		deal(
			collateralToken,
			address(fpmmRouter),
			1000000000000000000 * 10 ** 6
		);

		_setLabels();
	}

	function _configureVault() internal {
		fpmmRouter.setVault(address(vault));
	}

	function _configurePermissions() internal {
		fpmmRouter.setWhitelistContract(
			0x0008496E2f6862e4fA69805BfC2a27D267dfeB23
		);

		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);

		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(conditionalTokens),
			true
		);
	}

	function _createMarket(
		string memory createMarketQuestion,
		uint256 funding
	) public returns (uint256 marketID, IFixedProductMarketMaker fpmm) {
		bytes32 questionID = keccak256(
			abi.encodePacked(address(owner), createMarketQuestion)
		);

		vm.startPrank(owner);
		if (funding > 0)
			IERC20(collateralToken).approve(address(fpmmRouter), funding);

		marketID = fpmmRouter.createMarket(
			collateralToken,
			funding,
			fee,
			questionID,
			outComeSlots
		);
		address marketAddress = fpmmRouter.getMarketAddress(marketID);
		fpmm = IFixedProductMarketMaker(marketAddress);
		vm.stopPrank();
	}

	function _buyOutcomeTokens(
		uint256 marketID,
		address buyer
	) internal returns (uint256 tokensBought) {
		_depositInVault(buyer, fundingAmount);

		vm.prank(owner);
		tokensBought = fpmmRouter.buyOutcomeTokens(
			marketID,
			fundingAmount / 2,
			outcomeIndex,
			minOutcomeTokensToBuy,
			buyer
		);
	}

	function _addLiquidity(
		uint256 marketID,
		address provider
	) internal returns (uint256 sharesMinted) {
		uint256[] memory distributionHint = _getDistributionHint(false);

		deal(collateralToken, provider, fundingAmount);

		vm.startPrank(provider);
		IERC20(collateralToken).approve(address(fpmmRouter), fundingAmount);

		sharesMinted = fpmmRouter.addLiquidity(
			marketID,
			fundingAmount,
			distributionHint,
			collateralToken
		);
		vm.stopPrank();
	}

	function _depositInVault(address depositer, uint256 amount) internal {
		deal(collateralToken, depositer, amount);

		vm.startPrank(depositer);

		IERC20(collateralToken).approve(address(vault), type(uint256).max);
		vault.deposit(amount, collateralToken);

		vm.stopPrank();

		vm.prank(address(vault));
		IConditionalTokens(conditionalTokens).setApprovalForAll(
			address(fpmmRouter),
			true
		);
	}

	function _getDistributionHint(
		bool invalidLength
	) internal pure returns (uint256[] memory distributionHint) {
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

	function _setLabels() internal {
		vm.label(address(fpmmRouter), "FPMMRouterV2");
		vm.label(address(whitelist), "Whitelist");
		vm.label(address(vault), "Rewarder");
		vm.label(collateralToken, "CollateralToken");
		vm.label(randomUser, "randomUser");
		vm.label(randomUser1, "randomUser1");
		vm.label(owner, "owner");
	}
}
