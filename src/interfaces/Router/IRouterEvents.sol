// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

interface IRouterEvents {
    event MarketCreated(
        uint256[] marketIDs, address[] marketAddress, string marketType, uint256 optionsCount
    );

    event LiquidityAdded(uint256 indexed marketID, uint256 amount, uint256 sharesMinted);

    event LiquidityRemoved(uint256 indexed marketID, uint256 sharesRemoved);

    event TokensBought(
        address buyer,
        uint256 indexed marketID,
        uint256 outcomeIndex,
        uint256 investment,
        uint256 tokensBought
    );

    event TokensSold(
        address seller,
        uint256 indexed marketID,
        uint256 outcomeIndex,
        uint256 tokensSold,
        uint256 returnAmount
    );

    event RewardsClaimed(
        address indexed user,
        uint256 indexed marketID,
        uint256 indexed outcomeIndex,
        uint256 collateralAmount
    );

    event MarketClosed(uint256 indexed marketID, uint256 outcomeIndexOfWinner);

    event MultiBinaryMarketCreated(uint256[] marketIDs);

    event VaultSet(address oldVault, address newVault);
}
