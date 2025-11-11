// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

struct UserData {
    mapping(address => uint256) balances;
    mapping(uint256 => uint256[32]) outcomeTokens;
}

library VaultStorage {
    struct VaultData {
        mapping(address => UserData) usersData;
        address[] tokenAddresses;
        address router;
    }

    bytes32 constant VAULT_STORAGE_POSITION = keccak256("vault.diamond.storage");

    function getVaultStorage() internal pure returns (VaultData storage s) {
        bytes32 position = VAULT_STORAGE_POSITION;
        assembly {
            s.slot := position
        }
    }
}
