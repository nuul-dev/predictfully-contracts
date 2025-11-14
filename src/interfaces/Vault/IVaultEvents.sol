// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IVaultEvents {
	event Deposited(address indexed user, address indexed tokenAddress, uint256 amount);
	event Withdrawn(address indexed addressUser, address indexed tokenAddress, uint256 amount);

	event BalancesDecreasedOnBuy(
		address indexed from,
		address indexed to,
		address indexed tokenAddress,
		uint256 amount,
		uint256 sharesAmount,
		uint256 marketID,
		uint256 shareIndex
	);
	event BalancesIncreasedOnSell(
		address indexed to,
		address indexed tokenAddress,
		uint256 amount,
		uint256 sharesAmount,
		uint256 marketID,
		uint256 shareIndex
	);

	event EmergencyWithdrawn(address indexed to, uint256 amount);

	event UserBalanceIncreased(address indexed caller, address indexed to, uint256 amount);
	event UserBalanceDecreased(address indexed caller, address indexed to, uint256 amount);

	event NewTokenAdded(address indexed caller, address indexed newToken);
	event TokenRemoved(address indexed caller, address indexed removedToken);

	event RouterUpdated(
		address indexed caller,
		address indexed oldRouter,
		address indexed newRouter
	);

	event VaultInitialized(address indexed owner, address indexed addressesProvider);
}
