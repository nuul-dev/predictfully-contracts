// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IVaultErrors} from "./IVaultErrors.sol";
import {IVaultEvents} from "./IVaultEvents.sol";

interface IVault {
    function deposit(uint256 amount, address tokenAddress) external;

    function withdraw(uint256 amount, address tokenAddress) external;

    function decreaseBalancesOnBuy(
        address from,
        address to,
        address tokenAddress,
        uint256 amount,
        uint256 outcomeTokensAmount,
        uint256 marketID,
        uint256 outcomeTokenIndex
    ) external returns (uint256);

    function increaseBalancesOnSell(
        address to,
        address tokenAddress,
        uint256 amount,
        uint256 outcomeTokensAmount,
        uint256 marketID,
        uint256 outcomeTokenIndex
    ) external returns (uint256);

    function emergencyWithdraw() external;

    function transferOutcomeTokens(address to, uint256 positionID, uint256 outcomeTokensAmount)
        external;

    function increaseUserPointsBalance(address user, uint256 amount) external;

    function decreaseUserPointsBalance(address user, uint256 amount) external;

    function balanceOf(address user, address tokenAddress) external view returns (uint256 amount);

    function getUserMarketOutcomeTokens(address user, uint256 marketID)
        external
        view
        returns (uint256[32] memory outcomeTokens);
}
