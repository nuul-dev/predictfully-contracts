// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/FPMMHelper.sol";
import "./deployConfig.sol";

contract DeployFPMMHelper is Script {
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

		FPMMHelper helper = new FPMMHelper(
			factoryAddress,
			conditionalTokensAddress
		);

		console.log("fpmmHelper deployed at:", address(helper));

		// Get block number after deployment to confirm
		uint256 deployedBlock = vm.getBlockNumber();
		console.log("Contract deployed at block number:", deployedBlock);

		vm.stopBroadcast();

		require(address(helper) != address(0), "Deployment failed");

		string memory addressOutput = vm.toString(address(helper));
		string memory outputFile = "deployed-addresses.txt";
		string memory outputContent = string(
			abi.encodePacked(
				"fpmmHelper: ",
				addressOutput,
				"\nDeployed at block: ",
				vm.toString(deployedBlock)
			)
		);
		vm.writeFile(outputFile, outputContent);

		console.log("Deployment complete. Address saved to", outputFile);
	}
}
