// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/interfaces/IERC20.sol";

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

	function safeTransferFrom(
		address from,
		address to,
		uint256 id,
		uint256 amount,
		bytes calldata data
	) external;

	function getPositionId(
		IERC20 collateralToken,
		bytes32 collectionId
	) external pure returns (uint256);

	function getCollectionId(
		bytes32 parentCollectionId,
		bytes32 conditionId,
		uint256 indexSet
	) external view returns (bytes32);
}
