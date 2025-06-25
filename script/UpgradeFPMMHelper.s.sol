// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/FPMMHelper.sol";
import "./deployConfig.sol";

contract UpgradeFPMMHelper is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address proxyAddress = 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976;

		console.log("Upgrading proxy at:", proxyAddress);
		console.log("Owner:", DeployConfig.OWNER);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startBroadcast(privateKey);

		FPMMHelper newImplementation = new FPMMHelper();
		console.log(
			"New implementation deployed at:",
			address(newImplementation)
		);

		FPMMHelper proxy = FPMMHelper(proxyAddress);

		proxy.upgradeToAndCall(address(newImplementation), "");

		console.log("Proxy upgraded successfully!");
		console.log("Proxy address:", proxyAddress);
		console.log("New implementation:", address(newImplementation));

		vm.stopBroadcast();

		string memory upgradeInfo = string(
			abi.encodePacked(
				"Proxy upgraded at block: ",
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
