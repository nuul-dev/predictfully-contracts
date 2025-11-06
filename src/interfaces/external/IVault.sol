// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IVault {
	/* ======== ERRORS ======== */
	error InsufficientAmount(uint256 actualAmount, uint256 minExpectedAmount);
	error ZeroAmount();
	error ZeroAddress();
	error TokenAlreadyExists();

	/* ======== EVENTS ======== */
	event Deposited(
		address indexed user,
		address indexed tokenAddress,
		uint256 amount
	);
	event Withdrawn(
		address indexed addressUser,
		address indexed tokenAddress,
		uint256 amount
	);

	event BalancesDecreasedOnBuy(
		address indexed from,
		address indexed to,
		address indexed tokenAddress,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	);
	event BalancesIncreasedOnSell(
		address indexed to,
		address indexed tokenAddress,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	);

	event EmergencyWithdrawn(address indexed to, uint256 amount);

	event UserBalanceIncreased(
		address indexed caller,
		address indexed to,
		uint256 amount
	);
	event UserBalanceDecreased(
		address indexed caller,
		address indexed to,
		uint256 amount
	);

	event NewTokenAdded(address indexed caller, address indexed newToken);

	event RouterUpdated(
		address indexed caller,
		address indexed oldRouter,
		address indexed newRouter
	);

	/* ======== FUNCTIONS ======== */
	function deposit(uint256 amount, address tokenAddress) external;

	function withdraw(uint256 amount, address tokenAddress) external;

	function decreaseBalancesOnBuy(
		address from,
		address to,
		address tokenAddress,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function increaseBalancesOnSell(
		address to,
		address tokenAddress,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function emergencyWithdraw() external;

	function transferOutcomeTokens(
		address to,
		uint256 positionID,
		uint256 outcomeTokensAmount
	) external;

	function increaseUserPointsBalance(address user, uint256 amount) external;

	function decreaseUserPointsBalance(address user, uint256 amount) external;

	function balanceOf(
		address user,
		address tokenAddress
	) external view returns (uint256 amount);

	function getUserMarketOutcomeTokens(
		address user,
		uint256 marketID
	) external view returns (uint256[32] memory outcomeTokens);
}
