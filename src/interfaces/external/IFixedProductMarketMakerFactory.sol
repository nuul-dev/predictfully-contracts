// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IFixedProductMarketMakerFactory {
    function createFixedProductMarketMaker(
        address conditionalTokens,
        address collateralToken,
        bytes32[] calldata conditionIds,
        uint256 fee
    ) external returns (address);
}
