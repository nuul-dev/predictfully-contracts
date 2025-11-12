// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Test} from "forge-std/Test.sol";

import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {DevConfig} from "test/DevConfig.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

import {AddressesProvider} from "src/misc/AddressesProvider.sol";

contract BaseSetUp is Test {
	address public constant WHITELIST_ADDRESS = DevConfig.WHITELIST_ADDRESS;
	address public constant VAULT_ADDRESS = DevConfig.VAULT_ADDRESS;
	address public constant ROUTER_ADDRESS = DevConfig.ROUTER_ADDRESS;
	address public constant CONDITIONAL_TOKENS = DevConfig.CONDITIONAL_TOKENS;
	address public constant FACTORY = DevConfig.FACTORY;
	address public constant POINTS_ADDRESS = DevConfig.POINTS_ADDRESS;
	address public constant WAVAX_ADDRESS = DevConfig.WAVAX_ADDRESS;
	address public constant OWNER = DevConfig.OWNER;

	AddressesProvider public addressesProvider;
	ERC1967Proxy public proxyAddressesProvider;

	IWhitelist public whitelist;

	address public user = makeAddr("user");

	uint256 public amount = 200e18;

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

		_addToWhitelist(ROUTER_ADDRESS);

		vm.stopPrank();

		_setLabels();
	}

	function _addToWhitelist(address _user) internal {
		whitelist = IWhitelist(addressesProvider.getWhitelist());
		whitelist.addToWhitelist(_user);
	}

	function _setLabels() internal virtual {
		vm.label(user, "user");
		vm.label(OWNER, "OWNER");
		vm.label(WHITELIST_ADDRESS, "whitelist");
		vm.label(VAULT_ADDRESS, "vault");
		vm.label(ROUTER_ADDRESS, "ROUTER_ADDRESS");
		vm.label(CONDITIONAL_TOKENS, "conditionalTokens");
		vm.label(FACTORY, "factory");
		vm.label(WAVAX_ADDRESS, "wAvax");
		vm.label(POINTS_ADDRESS, "points");
	}
}
