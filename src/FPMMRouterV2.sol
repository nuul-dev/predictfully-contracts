// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {
	IFixedProductMarketMakerFactory
} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IFPMMRouterV2} from "src/interfaces/Router/IFPMMRouterV2.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";

import {
	MarketsStorage as ms,
	ClosingMarketData,
	Market
} from "src/libraries/storages/MarketsStorage.sol";

import {MarketManagerLib} from "src/libraries/managers/MarketManagerLib.sol";
import {LiquidityManagerLib} from "src/libraries/managers/LiquidityManagerLib.sol";
import {TradingManagerLib} from "src/libraries/managers/TradingManagerLib.sol";
import {RewardsManagerLib} from "src/libraries/managers/RewardsManagerLib.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";

import {Base, BaseStorage} from "src/Base.sol";

/**
 * @title FPMMRouterV2
 */
contract FPMMRouterV2 is IFPMMRouterV2, Base {
	constructor() {}

	function initialize(address owner, address addressesProvider) public initializer {
		super.initialize(owner);
		_setAddressesProvider(addressesProvider);

		emit RouterInitialized(msg.sender, addressesProvider);
	}

	function addLiquidity(
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external notZeroAmount(fundingAmount) returns (uint256 sharesMinted) {
		return
			LiquidityManagerLib.addLiquidity(
				marketID,
				fundingAmount,
				distributionHint,
				collateralToken
			);
	}

	function removeLiquidity(
		uint256 marketID,
		uint256 minCollateralToReceive
	) external notZeroAmount(minCollateralToReceive) onlyWhitelisted {
		LiquidityManagerLib.removeLiquidity(
			_getAddressesProvider(),
			marketID,
			minCollateralToReceive
		);
	}

	function withdrawMarketFees(uint256 marketID) external onlyOwner returns (uint256 feeAmount) {
		return LiquidityManagerLib.withdrawMarketFees(marketID);
	}

	function buyShares(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 optionID,
		uint256 minSharesToBuy,
		address buyer
	) external onlyWhitelisted nonReentrant returns (uint256 sharesBought) {
		return
			TradingManagerLib.buyShares(
				_getAddressesProvider(),
				marketID,
				investmentAmount,
				optionID,
				minSharesToBuy,
				buyer
			);
	}

	function sellShares(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 optionID,
		uint256 minReturnAmount,
		address seller
	) external onlyWhitelisted nonReentrant returns (uint256 sharesSold) {
		return
			TradingManagerLib.sellShares(
				_getAddressesProvider(),
				marketID,
				sharesToSell,
				optionID,
				minReturnAmount,
				seller
			);
	}

	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 shareSlotCount,
		bytes calldata data
	) external onlyWhitelisted returns (uint256 marketID, address marketAddress) {
		return
			MarketManagerLib.createMarket(
				_getAddressesProvider(),
				collateralToken,
				collateralAmount,
				fee,
				shareSlotCount,
				false,
				data
			);
	}

	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 marketsAmount,
		bytes calldata data
	) external onlyWhitelisted returns (uint256[] memory marketIDs) {
		return
			MarketManagerLib.createMultiBinaryMarket(
				_getAddressesProvider(),
				collateralToken,
				collateralAmount,
				fee,
				marketsAmount,
				data
			);
	}

	function cancelMarket(uint256 marketID) external onlyWhitelisted {
		MarketManagerLib.cancelMarket(_getAddressesProvider(), marketID);
	}

	function cancelMultiBinaryMarket(uint256[] calldata marketIDs) external onlyWhitelisted {
		MarketManagerLib.cancelMultiBinaryMarket(_getAddressesProvider(), marketIDs);
	}

	function closeMarket(uint256 optionID, uint256 marketID) external onlyWhitelisted {
		MarketManagerLib.closeMarket(_getAddressesProvider(), optionID, marketID);
	}

	function closeMultiBinaryMarket(
		ClosingMarketData[] calldata marketsToClose
	) external onlyWhitelisted {
		MarketManagerLib.closeMultiBinaryMarket(_getAddressesProvider(), marketsToClose);
	}
	function claimMarketRewards(
		uint256 marketID,
		uint256 optionID,
		address user
	) external notZeroAddress(user) {
		RewardsManagerLib.claimMarketRewards(_getAddressesProvider(), marketID, optionID, user);
	}

	function setAddressesProvider(
		address _addressesProvider
	) external onlyWhitelisted notZeroAddress(_addressesProvider) {
		_setAddressesProvider(_addressesProvider);
	}

	function calculateSharesBuyAmount(
		uint256 marketID,
		uint256 optionID,
		uint256 amount
	) external view notZeroAmount(amount) returns (uint256) {
		return UtilsLib.calcSharesForCollateral(marketID, optionID, amount);
	}

	function calcCollateralForShares(
		uint256 marketID,
		uint256 sharesToSell,
		uint256 optionID
	) external view returns (uint256) {
		return UtilsLib.calcCollateralForShares(marketID, sharesToSell, optionID);
	}

	function checkUsersMarketRewards(
		address user,
		uint256 marketID,
		uint256 optionID
	) external view returns (bool isWinner, uint256 tokensAmount) {
		return
			RewardsManagerLib.checkUsersMarketRewards(
				_getAddressesProvider(),
				user,
				marketID,
				optionID
			);
	}

	function getAddressesProvider() external view returns (address) {
		return address(_getAddressesProvider());
	}

	function markets(uint256 marketID) external view returns (Market memory) {
		return ms.getMarketsStorage().markets[marketID];
	}

	function getPositionIDs(uint256 marketID) external view returns (uint256[] memory) {
		return ms.getMarketsStorage().markets[marketID].positionIDs;
	}

	function getFPMM(uint256 marketID) external view returns (IFixedProductMarketMaker) {
		return UtilsLib.getFPMM(marketID);
	}

	function getSharePrices(uint256 marketID) external view returns (uint256[] memory) {
		return UtilsLib.getSharePrices(marketID);
	}
}
