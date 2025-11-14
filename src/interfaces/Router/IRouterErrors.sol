// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IRouterErrors {
	error SlippageTooHigh();
	error MarketDoesNotExist();

	error InvalidQuestionID();
	error InvalidshareSlotCount();
	error InvalidshareIndex();
	error InvalidDistributionHintSum();
	error InvalidDistributionHintLength();

	error ConditionNotResolved();
	error MarketAlreadyClosed();
	error MarketNotClosed();
}
