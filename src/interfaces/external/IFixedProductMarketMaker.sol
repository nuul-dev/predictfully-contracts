// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IFixedProductMarketMaker is IERC20 {
    function collateralToken() external view returns (IERC20);
    function addFunding(uint256 addedFunds, uint256[] memory distributionHint) external;
    function removeFunding(uint256 sharesToBurn) external;
    function removeFundingToCollateral(uint256 sharesToBurn) external;
    function buy(uint256 investmentAmount, uint256 outcomeIndex, uint256 minOutcomeTokensToBuy)
        external;
    function sell(uint256 returnAmount, uint256 outcomeIndex, uint256 maxOutcomeTokensToSell)
        external;
    function calcBuyAmount(uint256 investmentAmount, uint256 outcomeIndex)
        external
        view
        returns (uint256);
    function calcSellAmount(uint256 returnAmount, uint256 outcomeIndex)
        external
        view
        returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function withdrawFees(address account) external;
    function feesWithdrawableBy(address account) external view returns (uint256);
    function getPoolBalances() external view returns (uint256[] memory);
    function positionIds(uint256 index) external view returns (uint256);
    function conditionIds() external view returns (bytes32[] memory);
    function conditionIds(uint256 index) external view returns (bytes32);
    function feeDenominator() external view returns (uint256);
    function fee() external view returns (uint256);
}
