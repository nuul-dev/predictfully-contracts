// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.24;

interface Errors {
	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();

	error SlippageTooHigh();
	error MarketDoesNotExist();

	error InvalidQuestionID();
	error InvalidOutcomeSlotCount();
	error InvalidOutcomeIndex();
	error InvalidDistributionHintSum();
	error InvalidDistributionHintLength();

	error ConditionNotResolved();
	error MarketAlreadyClosed();
	error MarketNotClosed();

	error NotWhitelisted();

	error TransferFailed();
}
