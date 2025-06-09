pragma solidity ^0.8.24;

library DevConfig {
	address public constant OWNER = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
	address public constant COLLATERAL_TOKEN =
		0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
	address public constant FACTORY =
		0x0Ed3D9B1659969038613E0f8e8b10384941fdE0c;
	address public constant CONDITIONAL_TOKENS =
		0x938d59DA07F52887f701E82a7CCd654a55C1593d;
	address public constant RANDOM_USER =
		0x742d35CC6634C0532925A3B844F5131BFf523CE8;

	string public constant LOCALHOST_RPC_URL = "http://localhost:8545";
}
