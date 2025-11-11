// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

struct UsersRewardData {
    uint256 lastClaimDailyRewardTimestamp;
    uint256 streak;
}

struct RewarderData {
    mapping(address => UsersRewardData) userRewardData;
    uint256 baseReward;
    uint256 dailyBonus;
    uint256 maxStreak;
}

library RewarderStorage {
    bytes32 constant REWARDER_STORAGE_POSITION = keccak256("rewarder-storage");

    function getRewarderStorage() internal pure returns (RewarderData storage s) {
        bytes32 position = REWARDER_STORAGE_POSITION;
        assembly {
            s.slot := position
        }
    }
}
