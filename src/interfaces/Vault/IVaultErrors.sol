// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IVaultErrors {
	/* ======== ERRORS ======== */
	error InsufficientAmount(uint256 actualAmount, uint256 minExpectedAmount);
	error TokenAlreadyExists();
}
