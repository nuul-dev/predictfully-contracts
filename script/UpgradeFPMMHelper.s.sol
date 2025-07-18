// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/FPMMRouter.sol";
import "./deployConfig.sol";

contract UpgradeFPMMRouter is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address proxyAddress = 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7;

		console.log("Upgrading proxy at:", proxyAddress);
		console.log("Owner:", DeployConfig.OWNER);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
		vm.startBroadcast(privateKey);

		FPMMRouter newImplementation = new FPMMRouter();
		console.log(
			"New implementation deployed at:",
			address(newImplementation)
		);

		FPMMRouter proxy = FPMMRouter(proxyAddress);

		proxy.upgradeToAndCall(
			address(newImplementation),
			abi.encodeWithSignature("initialize5()")
		);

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
