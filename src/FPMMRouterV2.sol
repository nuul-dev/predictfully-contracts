// SPDX-License-IDentifier: MIT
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
import {LiquidityManagerLib} from "src/libraries/Managers/LiquidityManagerLib.sol";
import {TradingManagerLib} from "src/libraries/Managers/TradingManagerLib.sol";
import {RewardsManagerLib} from "src/libraries/Managers/RewardsManagerLib.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";

import {Base} from "src/Base.sol";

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

	// TODO: Add modifier to check if market is active in LIB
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
		uint256 sharesToBurn
	) external notZeroAmount(sharesToBurn) {
		LiquidityManagerLib.removeLiquidity(marketID, sharesToBurn);
	}

	function withdrawMarketFees(uint256 marketID) external onlyOwner returns (uint256 feeAmount) {
		return LiquidityManagerLib.withdrawMarketFees(marketID);
	}

	// TODO: Add modifier to check if market is active in LIB
	function buyOutcomeTokens(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) external onlyWhitelisted nonReentrant returns (uint256 outcomeTokensBought) {
		return
			TradingManagerLib.buyOutcomeTokens(
				_getAddressesProvider(),
				marketID,
				investmentAmount,
				outcomeIndex,
				minOutcomeTokensToBuy,
				buyer
			);
	}

	// TODO: Add modifier to check if market is active in LIB
	function sellOutcomeTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	) external onlyWhitelisted nonReentrant returns (uint256 outcomeTokensSold) {
		return
			TradingManagerLib.sellOutcomeTokens(
				_getAddressesProvider(),
				marketID,
				outcomeTokensToSell,
				outcomeIndex,
				minReturnAmount,
				seller
			);
	}

	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		uint256 outcomeSlotCount,
		bytes calldata data
	) external onlyWhitelisted returns (uint256 marketID, address marketAddress) {
		return
			MarketManagerLib.createMarket(
				_getAddressesProvider(),
				collateralToken,
				collateralAmount,
				fee,
				outcomeSlotCount,
				false,
				data
			);
	}

	function closeMarket(uint256 outcomeIndex, uint256 marketID) external onlyWhitelisted {
		MarketManagerLib.closeMarket(_getAddressesProvider(), outcomeIndex, marketID);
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

	function closeMultiBinaryMarket(
		ClosingMarketData[] calldata marketsToClose
	) external onlyWhitelisted {
		MarketManagerLib.closeMultiBinaryMarket(_getAddressesProvider(), marketsToClose);
	}
	function claimMarketRewards(
		uint256 marketID,
		uint256 outcomeIndex,
		address user
	) external notZeroAddress(user) {
		RewardsManagerLib.claimMarketRewards(_getAddressesProvider(), marketID, outcomeIndex, user);
	}

	function setAddressesProvider(
		address _addressesProvider
	) external onlyWhitelisted notZeroAddress(_addressesProvider) {
		_setAddressesProvider(_addressesProvider);
	}

	function getAddressesProvider() external view returns (address) {
		return BaseStorage.getBaseStorage().addressesProvider;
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

	function getOutcomePrices(uint256 marketID) external view returns (uint256[] memory) {
		return UtilsLib.getOutcomePrices(marketID);
	}

	function calculateSharesBuyAmount(
		uint256 marketID,
		uint256 outcomeIndex,
		uint256 amount
	) external view notZeroAmount(amount) returns (uint256) {
		return UtilsLib.calculateSharesBuyAmount(marketID, outcomeIndex, amount);
	}

	function calcReturnAmountForTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) external view returns (uint256) {
		return
			TradingManagerLib.calcReturnAmountForTokens(
				marketID,
				outcomeTokensToSell,
				outcomeIndex
			);
	}

	function checkUsersMarketRewards(
		address user,
		uint256 marketID,
		uint256 optionID
	) external view returns (bool, uint256) {
		return RewardsManagerLib.checkUsersMarketRewards(user, marketID, optionID);
	}
}
