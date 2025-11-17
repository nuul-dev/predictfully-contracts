// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IRouterEvents} from "./IRouterEvents.sol";
import {IRouterErrors} from "./IRouterErrors.sol";
import {ClosingMarketData} from "src/libraries/storages/MarketsStorage.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {Market} from "src/libraries/storages/MarketsStorage.sol";
// TODO: set function on its order in code
interface IFPMMRouterV2 is IRouterEvents, IRouterErrors {
	function addLiquidity(
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external returns (uint256 sharesMinted);
	function removeLiquidity(uint256 marketID, uint256 minCollateralToReceive) external;
	function withdrawMarketFees(uint256 marketID) external returns (uint256 feeAmount);

	function buyShares(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 optionID,
		uint256 minSharesToBuy,
		address buyer
	) external returns (uint256 sharesBought);
	function sellShares(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 optionID,
		uint256 minReturnAmount,
		address seller
	) external returns (uint256 sharesSold);

	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 shareSlotCount,
		bytes calldata data
	) external returns (uint256 marketID, address marketAddress);
	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 marketsAmount,
		bytes calldata data
	) external returns (uint256[] memory marketIDs);

	function closeMarket(uint256 optionID, uint256 marketID) external;
	function closeMultiBinaryMarket(ClosingMarketData[] calldata marketsToClose) external;

	function cancelMarket(uint256 marketID) external;
	function cancelMultiBinaryMarket(uint256[] calldata marketIDs) external;

	function claimMarketRewards(uint256 marketID, uint256 optionID, address user) external;

	function setAddressesProvider(address _addressesProvider) external;

	function calculateSharesBuyAmount(
		uint256 marketID,
		uint256 optionID,
		uint256 amount
	) external view returns (uint256);
	function calcCollateralForShares(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 optionID
	) external view returns (uint256);

	function checkUsersMarketRewards(
		address user,
		uint256 marketID,
		uint256 optionID
	) external view returns (bool, uint256);

	function getAddressesProvider() external view returns (address);
	function markets(uint256 marketID) external view returns (Market memory);
	function getPositionIDs(uint256 marketID) external view returns (uint256[] memory);
	function getFPMM(uint256 marketID) external view returns (IFixedProductMarketMaker);
	function getSharePrices(uint256 marketID) external view returns (uint256[] memory);
}
