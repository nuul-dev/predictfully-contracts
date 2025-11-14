// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {FPMMRouterV2} from "../src/FPMMRouterV2.sol";
import {Vault} from "../src/Vault.sol";
import {AddressesProvider} from "../src/misc/AddressesProvider.sol";
import {DeployConfig} from "./deployConfig.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployFPMMRouterV2 is Script {
	function run() external {
		uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
		address deployerAddress = DeployConfig.OWNER;

		console.log("Deployer Address:", deployerAddress);

		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		uint256 deploymentBlock = vm.getBlockNumber();
		console.log("Deployment will occur at block number:", deploymentBlock);

		vm.startBroadcast(privateKey);

		// Step 1: Deploy AddressesProvider implementation
		AddressesProvider addressesProviderImpl = new AddressesProvider();
		console.log(
			"AddressesProvider implementation deployed at:",
			address(addressesProviderImpl)
		);

		// Step 2: Deploy AddressesProvider proxy with placeholder initialization
		bytes memory addressesProviderInitData = abi.encodeWithSelector(
			AddressesProvider.initialize.selector,
			deployerAddress,
			DeployConfig.WHITELIST_ADDRESS,
			address(0), // vault - will be set later
			address(0), // router - will be set later
			DeployConfig.CONDITIONAL_TOKENS,
			DeployConfig.FACTORY,
			DeployConfig.POINTS_ADDRESS,
			DeployConfig.WAVAX_ADDRESS
		);

		ERC1967Proxy addressesProviderProxy = new ERC1967Proxy(
			address(addressesProviderImpl),
			addressesProviderInitData
		);
		console.log("AddressesProvider proxy deployed at:", address(addressesProviderProxy));

		AddressesProvider addressesProvider = AddressesProvider(address(addressesProviderProxy));

		// Step 3: Deploy Vault implementation
		Vault vaultImpl = new Vault();
		console.log("Vault implementation deployed at:", address(vaultImpl));

		// Step 4: Deploy Vault proxy
		bytes memory vaultInitData = abi.encodeWithSelector(
			Vault.initialize.selector,
			deployerAddress,
			address(addressesProvider)
		);

		ERC1967Proxy vaultProxy = new ERC1967Proxy(address(vaultImpl), vaultInitData);
		console.log("Vault proxy deployed at:", address(vaultProxy));

		// Step 5: Deploy FPMMRouterV2 implementation
		FPMMRouterV2 routerImpl = new FPMMRouterV2();
		console.log("FPMMRouterV2 implementation deployed at:", address(routerImpl));

		// Step 6: Deploy FPMMRouterV2 proxy
		bytes memory routerInitData = abi.encodeWithSelector(
			FPMMRouterV2.initialize.selector,
			deployerAddress,
			address(addressesProvider)
		);

		ERC1967Proxy routerProxy = new ERC1967Proxy(address(routerImpl), routerInitData);
		console.log("FPMMRouterV2 proxy deployed at:", address(routerProxy));

		// Step 7: Update AddressesProvider with Vault and Router addresses
		addressesProvider.setVault(address(vaultProxy));
		console.log("AddressesProvider.vault set to:", address(vaultProxy));

		addressesProvider.setRouter(address(routerProxy));
		console.log("AddressesProvider.router set to:", address(routerProxy));

		uint256 deployedBlock = vm.getBlockNumber();
		console.log("All contracts deployed at block number:", deployedBlock);

		vm.stopBroadcast();

		// Verify deployments
		require(
			address(addressesProviderProxy) != address(0),
			"AddressesProvider deployment failed"
		);
		require(address(vaultProxy) != address(0), "Vault deployment failed");
		require(address(routerProxy) != address(0), "Router deployment failed");

		// Save deployment info
		string memory outputFile = "deployed-addresses.txt";
		string memory outputContent = string(
			abi.encodePacked(
				"AddressesProvider (proxy): ",
				vm.toString(address(addressesProviderProxy)),
				"\nAddressesProvider (implementation): ",
				vm.toString(address(addressesProviderImpl)),
				"\n\nVault (proxy): ",
				vm.toString(address(vaultProxy)),
				"\nVault (implementation): ",
				vm.toString(address(vaultImpl)),
				"\n\nFPMMRouterV2 (proxy): ",
				vm.toString(address(routerProxy)),
				"\nFPMMRouterV2 (implementation): ",
				vm.toString(address(routerImpl)),
				"\n\nDeployed at block: ",
				vm.toString(deployedBlock)
			)
		);
		vm.writeFile(outputFile, outputContent);

		console.log("\n=== Deployment Summary ===");
		console.log("AddressesProvider proxy:", address(addressesProviderProxy));
		console.log("Vault proxy:", address(vaultProxy));
		console.log("Router proxy:", address(routerProxy));
		console.log("Deployment info saved to:", outputFile);
	}
}
