// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {BaseSetUp} from "test/BaseSetUp.sol";

import {Vault} from "src/Vault.sol";
import {VaultHarness} from "test/Harnesses/VaultHarness.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract VaultSetUp is BaseSetUp {
	address public constant USDT_ADDRESS = 0x02823f9B469960Bb3b1de0B3746D4b95B7E35543;
	address public constant UNISWAP_TOKEN_ADDRESS = 0x8eBAf22B6F053dFFeaf46f4Dd9eFA95D89ba8580;

	Vault public vault;
	VaultHarness public vaultHarness;

	ERC1967Proxy public proxyVault;
	ERC1967Proxy public proxyVaultHarness;

	address public admin = makeAddr("admin");

	uint256 public marketID = 0;
	uint256 public outcomeTokenIndex = 0;
	uint256 public invalidAmount = amount * 2;
	uint256 public zeroAmount = 0;

	function setUp() public virtual override {
		super.setUp();

		vm.startPrank(OWNER);

		Vault vaultImpl = new Vault();

		bytes memory initDataVault = abi.encodeWithSelector(
			Vault.initialize.selector,
			OWNER,
			address(proxyAddressesProvider)
		);

		proxyVault = new ERC1967Proxy(address(vaultImpl), initDataVault);

		vault = Vault(payable(address(proxyVault)));

		VaultHarness vaultHarnessImpl = new VaultHarness();

		bytes memory initDataVaultHarness = abi.encodeWithSelector(
			VaultHarness.initializeForTest.selector,
			OWNER,
			address(proxyAddressesProvider)
		);
		proxyVaultHarness = new ERC1967Proxy(address(vaultHarnessImpl), initDataVaultHarness);

		vaultHarness = VaultHarness(payable(address(proxyVaultHarness)));

		_setTokenOnVault();
		_addToWhitelist(admin);

		vm.stopPrank();

		_setLabels();
	}

	function _dealAllTokens(address to, uint256 _amount) internal {
		deal(POINTS_ADDRESS, to, _amount);
		deal(WAVAX_ADDRESS, to, _amount);
		deal(USDT_ADDRESS, to, _amount);
	}

	function _approveAllTokens(uint256 _amount) internal {
		IERC20(POINTS_ADDRESS).approve(address(vault), _amount);
		IERC20(WAVAX_ADDRESS).approve(address(vault), _amount);
		IERC20(USDT_ADDRESS).approve(address(vault), _amount);
	}

	function _depositAllTokens(address to, uint256 _amount) internal {
		_dealAllTokens(to, _amount);

		vm.startPrank(to);

		_approveAllTokens(_amount);

		vault.deposit(_amount, POINTS_ADDRESS);
		vault.deposit(_amount, WAVAX_ADDRESS);
		vault.deposit(_amount, USDT_ADDRESS);

		vm.stopPrank();
	}

	function _getUserTokenBalancesOnVault(
		address _user
	) internal view returns (uint256 wAvaxBalance, uint256 pointsBalance, uint256 usdtBalance) {
		wAvaxBalance = vault.balanceOf(_user, WAVAX_ADDRESS);
		pointsBalance = vault.balanceOf(_user, POINTS_ADDRESS);
		usdtBalance = vault.balanceOf(_user, USDT_ADDRESS);
	}

	function _getUserSharesBalances(
		address _user
	)
		internal
		view
		returns (
			uint256[32] memory wAvaxShares,
			uint256[32] memory pointsShares,
			uint256[32] memory usdtShares
		)
	{
		wAvaxShares = vault.getUserMarketOutcomeTokens(_user, marketID);
		pointsShares = vault.getUserMarketOutcomeTokens(_user, marketID + 1);
		usdtShares = vault.getUserMarketOutcomeTokens(_user, marketID + 2);
	}

	function _decreaseBalancesOnBuyForAllTokens(uint256 _amount) internal {
		vm.startPrank(ROUTER_ADDRESS);

		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			WAVAX_ADDRESS,
			_amount,
			_amount,
			marketID,
			outcomeTokenIndex
		);
		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			POINTS_ADDRESS,
			_amount,
			_amount,
			marketID + 1,
			outcomeTokenIndex
		);
		vault.decreaseBalancesOnBuy(
			user,
			ROUTER_ADDRESS,
			USDT_ADDRESS,
			_amount,
			_amount,
			marketID + 2,
			outcomeTokenIndex
		);

		vm.stopPrank();
	}

	function _setTokenOnVault() internal {
		vault.addNewToken(WAVAX_ADDRESS);
		vault.addNewToken(USDT_ADDRESS);
		vault.addNewToken(POINTS_ADDRESS);

		vaultHarness.addNewToken(WAVAX_ADDRESS);
		vaultHarness.addNewToken(USDT_ADDRESS);
		vaultHarness.addNewToken(POINTS_ADDRESS);
	}

	function _setLabels() internal override {
		vm.label(admin, "admin");
	}
}
