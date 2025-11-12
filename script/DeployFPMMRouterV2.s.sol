 // // SPDX-License-Identifier: MIT
// pragma solidity ^0.8.27;

// import {Script} from "forge-std/Script.sol";
// import {console} from "forge-std/console.sol";
// import {FPMMRouterV2} from "../src/FPMMRouterV2.sol";
// import {DeployConfig} from "./deployConfig.sol";
// import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

// contract DeployFPMMRouterV2 is Script {
//     function run() external {
//         uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
//         address deployerAddress = DeployConfig.OWNER;

//         console.log("Deployer Address:", deployerAddress);

//         vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

//         uint256 deploymentBlock = vm.getBlockNumber();
//         console.log("Deployment will occur at block number:", deploymentBlock);

//         vm.startBroadcast(privateKey);

//         FPMMRouterV2 implementation = new FPMMRouterV2(
//             DeployConfig.FACTORY, DeployConfig.CONDITIONAL_TOKENS, DeployConfig.POINTS_ADDRESS
//         );
//         console.log("FPMMRouterV2 implementation deployed at:", address(implementation));

//         bytes memory initData = abi.encodeWithSelector(
//             FPMMRouterV2.initialize.selector,
//             deployerAddress,
//             DeployConfig.WHITELIST_ADDRESS,
//             DeployConfig.VAULT_ADDRESS,
//             DeployConfig.FACTORY,
//             DeployConfig.CONDITIONAL_TOKENS,
//             DeployConfig.POINTS_ADDRESS
//         );

//         ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
//         console.log("FPMMRouterV2 proxy deployed at:", address(proxy));

//         uint256 deployedBlock = vm.getBlockNumber();
//         console.log("Contract deployed at block number:", deployedBlock);

//         vm.stopBroadcast();

//         require(address(proxy) != address(0), "Deployment failed");

//         string memory proxyAddress = vm.toString(address(proxy));
//         string memory implAddress = vm.toString(address(implementation));
//         string memory outputFile = "deployed-addresses.txt";
//         string memory outputContent = string(
//             abi.encodePacked(
//                 "FPMMRouterV2 (proxy): ",
//                 proxyAddress,
//                 "\nFPMMRouterV2 (implementation): ",
//                 implAddress,
//                 "\nDeployed at block: ",
//                 vm.toString(deployedBlock)
//             )
//         );
//         vm.writeFile(outputFile, outputContent);

//         console.log("Deployment complete. Addresses saved to", outputFile);
//         console.log("Use proxy address for interactions:", address(proxy));
//     }
// }
