// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/fpmmHelper.sol";

contract DeployFPMMHelper is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address deployerAddress = vm.addr(privateKey);

		address factoryAddress = vm.envOr("FPMM_FACTORY_ADDRESS", address(0));
		address conditionalTokensAddress = vm.envOr(
			"CONDITIONAL_TOKENS_ADDRESS",
			address(0)
		);

		require(
			factoryAddress != address(0),
			"Factory address not set. Use FACTORY_ADDRESS env variable."
		);
		require(
			conditionalTokensAddress != address(0),
			"ConditionalTokens address not set. Use CONDITIONAL_TOKENS_ADDRESS env variable."
		);

		console.log("Deployer Address:", deployerAddress);
		console.log("Factory Address:", factoryAddress);
		console.log("ConditionalTokens Address:", conditionalTokensAddress);

		vm.createSelectFork(vm.envString("ETHEREUM_RPC_URL"));
		vm.startBroadcast(privateKey);

		FPMMHelper helper = new FPMMHelper(
			factoryAddress,
			conditionalTokensAddress
		);

		console.log("fpmmHelper deployed at:", address(helper));

		vm.stopBroadcast();

		require(address(helper) != address(0), "Deployment failed");

		string memory addressOutput = vm.toString(address(helper));
		string memory outputFile = "deployed-addresses.txt";
		string memory outputContent = string(
			abi.encodePacked("fpmmHelper: ", addressOutput)
		);
		vm.writeFile(outputFile, outputContent);

		console.log("Deployment complete. Address saved to", outputFile);
	}
}
