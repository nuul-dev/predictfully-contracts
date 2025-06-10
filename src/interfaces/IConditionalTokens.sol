// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IConditionalTokens {
	function getOutcomeSlotCount(
		bytes32 conditionId
	) external view returns (uint256);

	function prepareCondition(
		address oracle,
		bytes32 questionId,
		uint outcomeSlotCount
	) external;

	function getConditionId(
		address oracle,
		bytes32 questionId,
		uint outcomeSlotCount
	) external view returns (bytes32);

	function setApprovalForAll(address operator, bool approved) external;
}
