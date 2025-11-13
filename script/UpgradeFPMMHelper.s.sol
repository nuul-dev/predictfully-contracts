 // // SPDX-License-Identifier: MIT
// pragma solidity ^0.8.27;

// import {Script} from "forge-std/Script.sol";
// import {console} from "forge-std/console.sol";
// import {FPMMRouterV2} from "../src/FPMMRouterV2.sol";
// import {DeployConfig} from "./deployConfig.sol";

// contract UpgradeFPMMRouter is Script {
//     function run() external {
//         uint256 privateKey = vm.envUint("OWNER_PRIVATE_KEY");
//         address proxyAddress = 0xf7d04160a40a14564ec6DE5ecdA6960D338ccD63;

//         console.log("Upgrading proxy at:", proxyAddress);
//         console.log("Owner:", DeployConfig.OWNER);

//         vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));
//         vm.startBroadcast(privateKey);

//         FPMMRouterV2 newImplementation = new FPMMRouterV2(
//             DeployConfig.FACTORY, DeployConfig.CONDITIONAL_TOKENS, DeployConfig.POINTS_ADDRESS
//         );
//         console.log("New implementation deployed at:", address(newImplementation));

//         FPMMRouterV2 proxy = FPMMRouterV2(proxyAddress);

//         proxy.upgradeToAndCall(address(newImplementation), "");

//         console.log("Proxy upgraded successfully!");
//         console.log("Proxy address:", proxyAddress);
//         console.log("New implementation:", address(newImplementation));

//         vm.stopBroadcast();

//         string memory upgradeInfo = string(
//             abi.encodePacked(
//                 "Proxy upgraded at block: ",
//                 vm.toString(vm.getBlockNumber()),
//                 "\nProxy address: ",
//                 vm.toString(proxyAddress),
//                 "\nNew implementation: ",
//                 vm.toString(address(newImplementation))
//             )
//         );
//         vm.writeFile("upgrade-info.txt", upgradeInfo);
//         console.log("Upgrade info saved to upgrade-info.txt");
//     }
// }
