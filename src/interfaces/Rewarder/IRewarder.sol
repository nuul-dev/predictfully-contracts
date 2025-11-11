// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IRewarderEvents} from "./IRewarderEvents.sol";

interface IRewarder is IRewarderEvents {
    function claimDailyReward() external returns (bool);

    function setBaseReward(uint256 _baseReward) external;

    function setDailyBonus(uint256 _dailyBonus) external;

    function setMaxStreak(uint256 _maxStreak) external;

    function getUserLastTimeClaim(address user) external view returns (uint256 lastTimeClaim);

    function getTodayRewardsAmount(address user) external view returns (uint256 resultAmount);
}
