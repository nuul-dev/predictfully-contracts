// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IRewarder {
	/* ======== ERRORS ======== */
	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();
	error FailedToDeposit();
	error TimeNotElapsed();
	error NotInWhiteList();
	error AddressToRemoveNotFound();

	/* ======== EVENTS ======== */
	event Deposit(address indexed user, uint256 amount);
	event Withdraw(address indexed addressUser, uint256 amount);
	event Claim(address indexed user, uint256 timestamp, uint256 amount);
	event IncreaseBalance(
		address indexed from,
		address indexed to,
		uint256 amount
	);
	event DecreaseBalance(
		address indexed from,
		address indexed to,
		uint256 amount
	);

	/* ======== STRUCTS ======== */
	// TODO add 3 bool var, for activity in social media
	struct UserRewardData {
		uint256 lastClaimTimestamp;
		uint256 streak;
		uint256 streakMultiplayer;
	}

	/* ======== FUNCTIONS ======== */
	function decreaseBalance(
		address from,
		address to,
		uint256 amount
	) external returns (uint256);
	function increaseBalance(
		address to,
		uint256 amount
	) external returns (uint256);
	function deposit(uint256 amount) external;
	function withdraw(uint256 amount) external;
	function claim(address user) external;
	function setWhiteList(address adminAddress) external;
	function removeFromWhiteList(address deleteUser) external;
	function balanceOf(address user) external view returns (uint256 amount);
}
