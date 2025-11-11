// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IFixedProductMarketMaker} from "../interfaces/external/IFixedProductMarketMaker.sol";
import {RouterStorage} from "./Storages/RouterStorage.sol";
import {IRouterErrors as Errors} from "../interfaces/Router/IRouterErrors.sol";
import {Base} from "src/Base.sol";

library UtilsLib {
    function getFPMM(RouterStorage.Storage storage s, uint256 marketID)
        internal
        view
        returns (IFixedProductMarketMaker)
    {
        address market = s.markets[marketID].marketAddress;
        if (market == address(0)) revert Errors.MarketDoesNotExist();
        return IFixedProductMarketMaker(market);
    }

    function getOutcomePrices(RouterStorage.Storage storage s, uint256 marketID)
        internal
        view
        returns (uint256[] memory prices)
    {
        address market = s.markets[marketID].marketAddress;
        if (market == address(0)) revert Errors.MarketDoesNotExist();

        uint256[] memory poolBalances = IFixedProductMarketMaker(market).getPoolBalances();
        prices = new uint256[](poolBalances.length);

        uint256 totalLiquidity = 0;
        for (uint256 i = 0; i < poolBalances.length; ++i) {
            totalLiquidity += poolBalances[i];
        }

        for (uint256 i = 0; i < poolBalances.length; ++i) {
            prices[i] = ((totalLiquidity - poolBalances[i]) * 1e18) / totalLiquidity;
        }
    }

    function calculateSharesBuyAmount(
        RouterStorage.Storage storage s,
        uint256 marketID,
        uint256 outcomeIndex,
        uint256 amount
    ) internal view notZeroAmount(amount) returns (uint256 returnAmount) {
        IFixedProductMarketMaker fpmm = getFPMM(s, marketID);
        return fpmm.calcBuyAmount(amount, outcomeIndex);
    }

    function hashUint256(uint256 value) internal pure returns (result bytes32) {
        assembly {
            mstore(0x00, value)
            result := keccak256(0x00, 0x20)
        }
    }

}
