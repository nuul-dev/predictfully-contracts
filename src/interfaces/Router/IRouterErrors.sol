// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

interface IRouterErrors {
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

    error TransferFailed();
}
