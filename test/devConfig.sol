pragma solidity ^0.8.24;

library DevConfig {
	address public constant OWNER = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
	address public constant COLLATERAL_TOKEN =
		0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E;
	address public constant FACTORY =
		0x9849832a1d8274aaeDb1112ad9686413461e7101;
	address public constant CONDITIONAL_TOKENS =
		0x158d291D8b47F056751cfF47d1eEcd19FDF9B6f8;
	address public constant RANDOM_USER =
		0x742d35CC6634C0532925A3B844F5131BFf523CE8;

	string public constant LOCALHOST_RPC_URL = "http://localhost:8545";
}
