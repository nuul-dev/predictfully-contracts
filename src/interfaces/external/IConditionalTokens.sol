// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IERC1155} from "@openzeppelin/contracts/interfaces/IERC1155.sol";

interface IConditionalTokens is IERC1155 {
    function getOutcomeSlotCount(bytes32 conditionId) external view returns (uint256);

    function prepareCondition(address oracle, bytes32 questionId, uint256 outcomeSlotCount)
        external;

    function getConditionId(address oracle, bytes32 questionId, uint256 outcomeSlotCount)
        external
        view
        returns (bytes32);

    function setApprovalForAll(address operator, bool approved) external;

    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes calldata data
    ) external;

    function redeemPositions(
        IERC20 collateralToken,
        bytes32 parentCollectionId,
        bytes32 conditionId,
        uint256[] calldata indexSets
    ) external;

    function getPositionId(IERC20 collateralToken, bytes32 collectionId)
        external
        pure
        returns (uint256);

    function getCollectionId(bytes32 parentCollectionId, bytes32 conditionId, uint256 indexSet)
        external
        view
        returns (bytes32);

    function payoutNumerators(bytes32 conditionId) external view returns (uint256[] memory);

    function payoutDenominator(bytes32 conditionId) external view returns (uint256);

    function reportPayouts(bytes32 questionId, uint256[] calldata payouts) external;
}
