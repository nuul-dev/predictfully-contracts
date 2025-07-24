// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IFPMMMultiBinaryRouter {
	struct ClosingMarketData {
		bytes32 questionId;
		uint256 outcomeIndexToPayout;
		uint256 marketId;
	}

	event MultiBinaryMarketCreated(uint256[] marketIds);

	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();

	error SlippageTooHigh();
	error MarketDoesNotExist();

	error InvalidQuestionId();
	error InvalidOutcomeSlotCount();
	error InvalidOutcomeIndex();
	error InvalidDistributionHintSum();
	error InvalidDistributionHintLength();

	error ConditionNotResolved();
	error MarketAlreadyClosed();
	error MarketNotClosed();

	error NotInWhitelist();
	error AddressToRemoveNotFound();

	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIds
	) external returns (uint256[] memory marketIds);

	function closeMultiBinaryMarket(
		ClosingMarketData[] memory marketsToClose
	) external;
}
