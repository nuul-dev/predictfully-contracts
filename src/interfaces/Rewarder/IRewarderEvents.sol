// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IRewarderEvents {
    event DailyRewardClaimed(address indexed user, uint256 timestamp, uint256 amount);

    event BaseRewardSet(address indexed caller, uint256 oldBaseReward, uint256 newBaseReward);
    event DailyBonusSet(address indexed caller, uint256 oldDailyBonus, uint256 newDailyBonus);
    event MaxStreakSet(address indexed caller, uint256 oldMaxStreak, uint256 newMaxStreak);
}
