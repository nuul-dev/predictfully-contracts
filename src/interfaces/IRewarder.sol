// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IRewarder {
	/* ======== ERRORS ======== */
	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();
	error FailedToDeposit();
	error TimeNotElapsed();
	error UserNotFound();

	/* ======== EVENTS ======== */
	event Deposit(address indexed user, uint256 amount);
	event Withdraw(address indexed addressUser, uint256 amount);
	event Claim(address indexed user, uint256 timestamp, uint256 amount);
	event Decrease(address indexed from, address indexed to, uint256 amount);
	event Increase(address indexed from, address indexed to, uint256 amount);

	/* ======== STRUCTS ======== */
	struct UserRewardData {
		uint256 lastClaimTimestamp;
		uint256 streak;
		uint256 streakMultiplayer;
	}

	/* ======== FUNCTIONS ======== */
	function balanceOf(address user) external view returns (uint256 amount);
	function deposit(uint256 amount) external;
	function increase(address from, address to, uint256 amount) external;
	function decrease(address from, address to, uint256 amount) external;
	function withdraw(uint256 amount) external;
	function claim(address user) external;
}
