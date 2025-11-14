// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {AddressesProvider} from "../src/misc/AddressesProvider.sol";
import {DeployConfig} from "./deployConfig.sol";

contract UpgradeAddressesProvider is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address proxyAddress = vm.envAddress("ADDRESSES_PROVIDER_PROXY_ADDRESS");

		console.log("Owner:", DeployConfig.OWNER);
		console.log("Upgrading AddressesProvider proxy at:", proxyAddress);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startBroadcast(privateKey);

		AddressesProvider newImplementation = new AddressesProvider();
		console.log("New implementation deployed at:", address(newImplementation));

		AddressesProvider proxy = AddressesProvider(proxyAddress);
		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("AddressesProvider upgraded successfully!");

		vm.stopBroadcast();

		string memory upgradeInfo = string(
			abi.encodePacked(
				"AddressesProvider upgraded at block: ",
				vm.toString(vm.getBlockNumber()),
				"\nProxy address: ",
				vm.toString(proxyAddress),
				"\nNew implementation: ",
				vm.toString(address(newImplementation))
			)
		);
		vm.writeFile("upgrade-info.txt", upgradeInfo);
		console.log("Upgrade info saved to upgrade-info.txt");
	}
}
