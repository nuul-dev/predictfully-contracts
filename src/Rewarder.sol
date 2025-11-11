// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

/* ====== EXTERNAL IMPORTS ====== */
import {Math} from "@openzeppelin/contracts/utils/math/Math.sol";
import {PausableUpgradeable} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin-contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

/* ====== INTERFACES IMPORTS ====== */
import {IRewarder} from "src/interfaces/Rewarder/IRewarder.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";

/* ====== LIBRARIES IMPORTS ====== */
import {RewarderStorage, UsersRewardData, RewarderData} from "src/libraries/Storages/RewarderStorage.sol";

contract Rewarder is IRewarder, PausableUpgradeable, OwnableUpgradeable, UUPSUpgradeable {
	/* ======== STATES ======== */
	IVault public immutable VAULT;

	/* ======== MODIFIERS ======== */
	modifier notZeroAddress(address _address) {
		if (_address == address(0)) revert ZeroAddress();
		_;
	}

	/* ======== CONSTRUCTOR AND INIT ======== */
	constructor(address _vault) {
		VAULT = IVault(_vault);

		_disableInitializers();
	}

	function initialize(address initialOwner) public notZeroAddress(initialOwner) initializer {
		__Ownable_init(initialOwner);
		__UUPSUpgradeable_init();

		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		rs.baseReward = 100e18;
		rs.dailyBonus = 5e18;
		rs.maxStreak = 30;
	}

	/* ======== EXTERNAL/PUBLIC ======== */
	function claimDailyReward() external whenNotPaused returns (bool) {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();

		uint256 userLastTimeClaimDaily = rs.userRewardData[msg.sender].lastClaimDailyRewardTimestamp;

		if (!_validateUserTimeToClaimDailyReward(userLastTimeClaimDaily)) {
			return false;
		}

		_updateUserRewardData();

		emit DailyRewardClaimed(msg.sender, userLastTimeClaimDaily, getTodayRewardsAmount(msg.sender));

		return true;
	}

	/* ======== INTERNAL ======== */
	function _updateUserRewardData() internal {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		UsersRewardData storage userData = rs.userRewardData[msg.sender];

		VAULT.increaseUserPointsBalance(msg.sender, getTodayRewardsAmount(msg.sender));

		if (_isStreakActive() && !_validateIfStreakMax()) {
			userData.streak++;
		} else if (!_isStreakActive()) {
			userData.streak = 1;
		}

		userData.lastClaimDailyRewardTimestamp = block.timestamp;
	}

	/* ======== ADMIN ======== */
	function setBaseReward(uint256 _baseReward) external whenNotPaused onlyOwner {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		uint256 oldBaseReward = rs.baseReward;

		rs.baseReward = _baseReward;

		emit BaseRewardSet(msg.sender, oldBaseReward, _baseReward);
	}

	function setDailyBonus(uint256 _dailyBonus) external whenNotPaused onlyOwner {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		uint256 oldDailyBonus = rs.dailyBonus;

		rs.dailyBonus = _dailyBonus;

		emit DailyBonusSet(msg.sender, oldDailyBonus, _dailyBonus);
	}

	function setMaxStreak(uint256 _maxStreak) external whenNotPaused onlyOwner {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		uint256 oldMaxStreak = rs.maxStreak;

		rs.maxStreak = _maxStreak;

		emit MaxStreakSet(msg.sender, oldMaxStreak, _maxStreak);
	}

	function pause() external onlyOwner {
		_pause();
	}

	function unpause() external onlyOwner {
		_unpause();
	}

	/* ======== VIEW ======== */

	function getUserLastTimeClaim(address user) public view notZeroAddress(user) returns (uint256 lastTimeClaim) {
		return RewarderStorage.getRewarderStorage().userRewardData[user].lastClaimDailyRewardTimestamp;
	}

	function getTodayRewardsAmount(address user) public view notZeroAddress(user) returns (uint256 resultAmount) {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		UsersRewardData storage userData = rs.userRewardData[user];

		uint256 sqrtStreakBonus = Math.sqrt(userData.streak);

		resultAmount = rs.baseReward + (rs.dailyBonus * sqrtStreakBonus);
	}

	function _validateUserTimeToClaimDailyReward(uint256 lastClaimDailyRewardTimestamp) internal view returns (bool) {
		return (block.timestamp >= lastClaimDailyRewardTimestamp + 1 days);
	}

	function _validateIfStreakMax() internal view returns (bool) {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		UsersRewardData storage userData = rs.userRewardData[msg.sender];

		return (userData.streak >= rs.maxStreak);
	}

	function _isStreakActive() internal view returns (bool) {
		RewarderData storage rs = RewarderStorage.getRewarderStorage();
		UsersRewardData storage userData = rs.userRewardData[msg.sender];

		if (userData.streak == 0) return false;

		return ((block.timestamp <= getUserLastTimeClaim(msg.sender) + 2 days));
	}

	function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
