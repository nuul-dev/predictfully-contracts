// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

library DevConfig {
	string public constant RPC_URL = "https://api.avax-test.network/ext/bc/C/rpc";

	address public constant OWNER = 0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6;
	address public constant RANDOM_USER = 0x742d35CC6634C0532925A3B844F5131BFf523CE8;

	address public constant COLLATERAL_TOKEN = 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38;
	address public constant POINTS_ADDRESS = 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38;
	address public constant CONDITIONAL_TOKENS = 0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE;

	address public constant WAVAX_ADDRESS = 0xd00ae08403B9bbb9124bB305C09058E32C39A48c;
	address public constant USDT_ADDRESS = 0x02823f9B469960Bb3b1de0B3746D4b95B7E35543;
	address public constant UNISWAP_TOKEN_ADDRESS = 0x8eBAf22B6F053dFFeaf46f4Dd9eFA95D89ba8580;

	address public constant FACTORY = 0xA0bEf6Bdb7E432be208dCbc1Dc80A8734F05Ba40;
	address public constant WHITELIST_ADDRESS = 0x0008496E2f6862e4fA69805BfC2a27D267dfeB23;

	address public constant ROUTER_ADDRESS = 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7;
	address public constant VAULT_ADDRESS = 0xa6dFaF506108453198B3eA9e3371249c148949b4;
}
