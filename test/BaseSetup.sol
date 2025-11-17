// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {DevConfig} from "test/DevConfig.sol";
import {AddressesProvider} from "src/misc/AddressesProvider.sol";
import {Vault} from "src/Vault.sol";

import {console} from "forge-std/console.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

contract BaseSetUp is Test {
	address public constant WHITELIST_ADDRESS = DevConfig.WHITELIST_ADDRESS;
	address public constant VAULT_ADDRESS = DevConfig.VAULT_ADDRESS;
	address public constant ROUTER_ADDRESS = DevConfig.ROUTER_ADDRESS;
	address public constant CONDITIONAL_TOKENS = DevConfig.CONDITIONAL_TOKENS;
	address public constant COLLATERAL_TOKEN = DevConfig.COLLATERAL_TOKEN;
	address public constant FACTORY = DevConfig.FACTORY;
	address public constant POINTS_ADDRESS = DevConfig.POINTS_ADDRESS;
	address public constant OWNER = DevConfig.OWNER;

	address public constant WAVAX_ADDRESS = DevConfig.WAVAX_ADDRESS;
	address public constant USDT_ADDRESS = DevConfig.USDT_ADDRESS;
	address public constant UNISWAP_TOKEN_ADDRESS = DevConfig.UNISWAP_TOKEN_ADDRESS;

	Vault public vault;
	AddressesProvider public addressesProvider;

	ERC1967Proxy public proxyVault;
	ERC1967Proxy public proxyAddressesProvider;

	IWhitelist public whitelist;

	address public user1 = makeAddr("user1");
	address public user2 = makeAddr("user2");

	uint256 public amount = 200e18;
	uint256 public zeroAmount = 0;
	uint256 public optionID = 1;

	string public rpcUrl = DevConfig.RPC_URL;

	function setUp() public virtual {
		vm.createSelectFork(rpcUrl);

		vm.startPrank(OWNER);

		AddressesProvider addressesProviderImpl = new AddressesProvider();

		bytes memory initData = abi.encodeWithSelector(
			AddressesProvider.initialize.selector,
			OWNER,
			WHITELIST_ADDRESS,
			VAULT_ADDRESS,
			ROUTER_ADDRESS,
			CONDITIONAL_TOKENS,
			FACTORY,
			POINTS_ADDRESS,
			WAVAX_ADDRESS
		);
		proxyAddressesProvider = new ERC1967Proxy(address(addressesProviderImpl), initData);

		addressesProvider = AddressesProvider(address(proxyAddressesProvider));

		Vault vaultImpl = new Vault();

		bytes memory initDataVault = abi.encodeWithSelector(
			Vault.initialize.selector,
			OWNER,
			address(addressesProvider)
		);
		proxyVault = new ERC1967Proxy(address(vaultImpl), initDataVault);

		vault = Vault(payable(address(proxyVault)));

		_addToWhitelist(ROUTER_ADDRESS);
		addressesProvider.setVault(address(vault));

		vm.stopPrank();

		_setLabels();
	}

	function _addToWhitelist(address _user) internal {
		whitelist = IWhitelist(addressesProvider.getWhitelist());
		whitelist.addToWhitelist(_user);
	}

	function _setLabels() internal virtual {
		vm.label(user1, "user1");
		vm.label(user2, "user2");
		vm.label(address(vault), "vault");
		vm.label(OWNER, "OWNER");
		vm.label(WHITELIST_ADDRESS, "whitelist");
		vm.label(ROUTER_ADDRESS, "ROUTER_ADDRESS");
		vm.label(CONDITIONAL_TOKENS, "conditionalTokens");
		vm.label(FACTORY, "factory");
		vm.label(WAVAX_ADDRESS, "wAvax");
		vm.label(POINTS_ADDRESS, "points");
	}
}
