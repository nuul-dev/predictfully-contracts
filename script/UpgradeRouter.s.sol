// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {FPMMRouterV2} from "../src/FPMMRouterV2.sol";
import {DeployConfig} from "./deployConfig.sol";

contract UpgradeRouter is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address proxyAddress = vm.envAddress("ROUTER_PROXY_ADDRESS");

		console.log("Owner:", DeployConfig.OWNER);
		console.log("Upgrading Router proxy at:", proxyAddress);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startBroadcast(privateKey);

		FPMMRouterV2 newImplementation = new FPMMRouterV2();
		console.log("New implementation deployed at:", address(newImplementation));

		FPMMRouterV2 proxy = FPMMRouterV2(proxyAddress);
		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("Router upgraded successfully!");

		vm.stopBroadcast();

		string memory upgradeInfo = string(
			abi.encodePacked(
				"Router upgraded at block: ",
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
