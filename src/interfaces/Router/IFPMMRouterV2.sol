// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IRouterEvents} from "./IRouterEvents.sol";
import {IRouterErrors} from "./IRouterErrors.sol";

interface IFPMMRouterV2 is IRouterEvents, IRouterErrors {
    function addLiquidity(
        uint256 marketID,
        uint256 fundingAmount,
        uint256[] calldata distributionHint,
        address collateralToken
    ) external returns (uint256 sharesMinted);

    function removeLiquidity(uint256 marketID, uint256 sharesToBurn) external;

    function claimRewards(uint256 marketID, uint256 outcomeIndex, address user) external;

    function buyOutcomeTokens(
        uint256 marketID,
        uint256 investmentAmount,
        uint256 outcomeIndex,
        uint256 minOutcomeTokensToBuy,
        address buyer
    ) external returns (uint256 outcomeTokensBought);

    function sellOutcomeTokens(
        uint256 marketID,
        uint256 returnAmount,
        uint256 outcomeIndex,
        uint256 maxOutcomeTokensToSell,
        address seller
    ) external returns (uint256 outcomeTokensSold);

    function setWhitelistContract(address _whitelistAddress) external;
    function setVault(address newRewarder) external;

    function getOutcomePrices(uint256 marketID) external view returns (uint256[] memory);

    function createMarket(
        address collateralToken,
        uint256 collateralAmount,
        uint256 fee,
        bytes32 questionID,
        uint256 outcomeSlotCount
    ) external returns (uint256 marketID, address marketAddress);

    function closeMarket(uint256 outcomeIndex, uint256 marketID) external;

    function withdrawMarketFees(uint256 marketID) external returns (uint256 feeAmount);

    function calculateSharesBuyAmount(uint256 marketID, uint256 outcomeIndex, uint256 amount)
        external
        view
        returns (uint256);
}
