// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IConditionalTokens {
	function getOutcomeSlotCount(
		bytes32 conditionId
	) external view returns (uint256);
}
