// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {Vault} from "../src/Vault.sol";
import {DeployConfig} from "./deployConfig.sol";

contract UpgradeVault is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address proxyAddress = vm.envAddress("VAULT_PROXY_ADDRESS");

		console.log("Owner:", DeployConfig.OWNER);
		console.log("Upgrading Vault proxy at:", proxyAddress);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startBroadcast(privateKey);

		Vault newImplementation = new Vault();
		console.log("New implementation deployed at:", address(newImplementation));

		Vault proxy = Vault(payable(proxyAddress));
		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("Vault upgraded successfully!");

		vm.stopBroadcast();

		string memory upgradeInfo = string(
			abi.encodePacked(
				"Vault upgraded at block: ",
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
