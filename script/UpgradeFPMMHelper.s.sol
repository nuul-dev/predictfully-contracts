// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {FPMMRouterV2} from "../src/FPMMRouterV2.sol";
import {Vault} from "../src/Vault.sol";
import {AddressesProvider} from "../src/misc/AddressesProvider.sol";
import {DeployConfig} from "./deployConfig.sol";

contract UpgradeFPMMRouter is Script {
	enum ContractType {
		Router,
		Vault,
		AddressesProvider
	}

	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");

		ContractType upgradeTarget = ContractType.Router;

		address routerProxyAddress = vm.envAddress("ROUTER_PROXY_ADDRESS");
		address vaultProxyAddress = vm.envAddress("VAULT_PROXY_ADDRESS");
		address addressesProviderProxyAddress = vm.envAddress("ADDRESSES_PROVIDER_PROXY_ADDRESS");

		console.log("Owner:", DeployConfig.OWNER);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startBroadcast(privateKey);

		if (upgradeTarget == ContractType.Router) {
			_upgradeRouter(routerProxyAddress);
		} else if (upgradeTarget == ContractType.Vault) {
			_upgradeVault(vaultProxyAddress);
		} else if (upgradeTarget == ContractType.AddressesProvider) {
			_upgradeAddressesProvider(addressesProviderProxyAddress);
		}

		vm.stopBroadcast();
	}

	function _upgradeRouter(address proxyAddress) internal {
		console.log("\n=== Upgrading Router ===");
		console.log("Proxy address:", proxyAddress);

		FPMMRouterV2 newImplementation = new FPMMRouterV2();
		console.log("New implementation deployed at:", address(newImplementation));

		FPMMRouterV2 proxy = FPMMRouterV2(proxyAddress);
		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("Router upgraded successfully!");

		_saveUpgradeInfo("Router", proxyAddress, address(newImplementation));
	}

	function _upgradeVault(address proxyAddress) internal {
		console.log("\n=== Upgrading Vault ===");
		console.log("Proxy address:", proxyAddress);

		Vault newImplementation = new Vault();
		console.log("New implementation deployed at:", address(newImplementation));

		Vault proxy = Vault(payable(proxyAddress));
		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("Vault upgraded successfully!");

		_saveUpgradeInfo("Vault", proxyAddress, address(newImplementation));
	}

	function _upgradeAddressesProvider(address proxyAddress) internal {
		console.log("\n=== Upgrading AddressesProvider ===");
		console.log("Proxy address:", proxyAddress);

		AddressesProvider newImplementation = new AddressesProvider();
		console.log("New implementation deployed at:", address(newImplementation));

		AddressesProvider proxy = AddressesProvider(proxyAddress);
		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("AddressesProvider upgraded successfully!");

		_saveUpgradeInfo("AddressesProvider", proxyAddress, address(newImplementation));
	}

	function _saveUpgradeInfo(
		string memory contractName,
		address proxyAddress,
		address newImplementation
	) internal {
		string memory upgradeInfo = string(
			abi.encodePacked(
				contractName,
				" upgraded at block: ",
				vm.toString(vm.getBlockNumber()),
				"\nProxy address: ",
				vm.toString(proxyAddress),
				"\nNew implementation: ",
				vm.toString(newImplementation)
			)
		);
		vm.writeFile("upgrade-info.txt", upgradeInfo);
		console.log("Upgrade info saved to upgrade-info.txt");
	}
}
