// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IRewarder {
	/* ======== ERRORS ======== */
	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();
	error FailedToDeposit();
	error TimeNotElapsed();
	error NotInWhitelist();
	error AddressToRemoveNotFound();

	/* ======== EVENTS ======== */
	event Deposit(address indexed user, uint256 amount);
	event Withdraw(address indexed addressUser, uint256 amount);
	event ClaimDailyReward(
		address indexed user,
		uint256 timestamp,
		uint256 amount
	);
	event IncreaseBalancesOnSell(
		address indexed from,
		address indexed to,
		uint256 amount
	);
	event DecreaseBalancesOnBuy(
		address indexed from,
		address indexed to,
		uint256 amount
	);
	event IncreaseUserBalance(
		address indexed caller,
		address indexed to,
		uint256 amount
	);
	event DecreaseUserBalance(
		address indexed caller,
		address indexed to,
		uint256 amount
	);

	/* ======== STRUCTS ======== */
	struct UserRewardData {
		uint256 lastClaimDailyRewardTimestamp;
		uint256 streak;
		uint256 streakBonus;
		mapping(uint256 => uint256[2]) outcomeTokens;
	}

	/* ======== FUNCTIONS ======== */
	function decreaseBalancesOnBuy(
		address from,
		address to,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketId,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function increaseBalancesOnSell(
		address to,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketId,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function transferOutcomeTokens(
		uint256 positionId,
		uint256 outcomeTokensAmount
	) external;

	function decreaseUserBalance(address user, uint256 amount) external;

	function increaseUserBalance(address user, uint256 amount) external;

	function deposit(uint256 amount) external;

	function withdraw(uint256 amount) external;

	function claimDailyReward(address user) external;

	function addToWhitelist(address adminAddress) external;

	function removeFromWhitelist(address deleteUser) external;

	function setMinReward(uint256 _minReward) external;

	function setDailyBonus(uint256 _dailyBonus) external;

	function setMaxStreak(uint256 _maxStreak) external;

	function balanceOf(address user) external view returns (uint256 amount);

	function getUserMarketOutcomeTokens(
		address user,
		uint256 marketId
	) external view returns (uint256[2] memory marketBalances);
}
