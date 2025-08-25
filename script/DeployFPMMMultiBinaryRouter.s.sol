// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/FPMMMultiBinaryRouter.sol";
import {DeployConfig} from "./deployConfig.sol";

import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployFPMMMultiBinaryRouter is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address deployerAddress = DeployConfig.OWNER;

		address factoryAddress = DeployConfig.FACTORY;
		address conditionalTokensAddress = DeployConfig.CONDITIONAL_TOKENS;

		require(
			factoryAddress != address(0),
			"Factory address not set. Please set FACTORY in deployConfig.sol."
		);
		require(
			conditionalTokensAddress != address(0),
			"ConditionalTokens address not set. Please set CONDITIONAL_TOKENS in deployConfig.sol."
		);

		console.log("Deployer Address:", deployerAddress);
		console.log("Factory Address:", factoryAddress);
		console.log("ConditionalTokens Address:", conditionalTokensAddress);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		// Get the current block number before deployment
		uint256 deploymentBlock = vm.getBlockNumber();
		console.log("Deployment will occur at block number:", deploymentBlock);

		vm.startBroadcast(privateKey);

		// Deploy implementation
		FPMMMultiBinaryRouter implementation = new FPMMMultiBinaryRouter();
		console.log("Implementation deployed at:", address(implementation));

		// Prepare initialization data
		bytes memory initData = abi.encodeWithSelector(
			FPMMMultiBinaryRouter.initialize.selector,
			deployerAddress
		);

		// Deploy proxy
		ERC1967Proxy proxy = new ERC1967Proxy(
			address(implementation),
			initData
		);
		console.log("Proxy deployed at:", address(proxy));

		// Get block number after deployment to confirm
		uint256 deployedBlock = vm.getBlockNumber();
		console.log("Contract deployed at block number:", deployedBlock);

		vm.stopBroadcast();

		require(address(proxy) != address(0), "Deployment failed");

		string memory proxyAddress = vm.toString(address(proxy));
		string memory implAddress = vm.toString(address(implementation));
		string memory outputFile = "deployed-addresses.txt";
		string memory outputContent = string(
			abi.encodePacked(
				"FPMMMultiBinaryRouter (proxy): ",
				proxyAddress,
				"\nFPMMMultiBinaryRouter (implementation): ",
				implAddress,
				"\nDeployed at block: ",
				vm.toString(deployedBlock)
			)
		);
		vm.writeFile(outputFile, outputContent);

		console.log("Deployment complete. Addresses saved to", outputFile);
		console.log("Use proxy address for interactions:", address(proxy));
	}
}
