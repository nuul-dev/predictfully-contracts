// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {IFixedProductMarketMakerFactory} from "src/interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IFixedProductMarketMaker} from "src/interfaces/external/IFixedProductMarketMaker.sol";
import {IFPMMRouterV2} from "src/interfaces/Router/IFPMMRouterV2.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {ERC1155ReceiverSupporter} from "helpers/src/ERC1155ReceiverSupporter.sol";

import {MarketManagerLib} from "src/libraries/Managers/MarketManagerLib.sol";
import {LiquidityManagerLib} from "src/libraries/Managers/LiquidityManagerLib.sol";
import {TradingManagerLib} from "src/libraries/Managers/TradingManagerLib.sol";
import {RewardsManagerLib} from "src/libraries/Managers/RewardsManagerLib.sol";
import {UtilsLib} from "src/libraries/UtilsLib.sol";

import {Base} from "src/Base.sol";

/**
 * @title FPMMRouterV2
 */
contract FPMMRouterV2 is IFPMMRouterV2, ERC1155ReceiverSupporter, Base {
	modifier onlyWhenActive(uint256 marketID) {
		if (s.markets[marketID].isClosed) revert MarketAlreadyClosed();
		_;
	}

	modifier onlyWhenClosed(uint256 marketID) {
		if (!s.markets[marketID].isClosed) revert MarketNotClosed();
		_;
	}

	constructor(address _factory, address _conditionalTokens, address _pointsAddress) {
		_disableInitializers();
	}

	function initialize(
		address _owner,
	) public initializer {
		super.initialize(_owner);
	}

	function addLiquidity(
		uint256 marketID,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external onlyWhenActive(marketID) notZeroAmount(fundingAmount) returns (uint256 sharesMinted) {
		return LiquidityManagerLib.addLiquidity(s, marketID, fundingAmount, distributionHint, collateralToken);
	}

	function removeLiquidity(uint256 marketID, uint256 sharesToBurn) external notZeroAmount(sharesToBurn) {
		LiquidityManagerLib.removeLiquidity(s, marketID, sharesToBurn);
	}

	function withdrawMarketFees(uint256 marketID) external onlyOwner returns (uint256 feeAmount) {
		return LiquidityManagerLib.withdrawMarketFees(s, marketID);
	}

	function buyOutcomeTokens(
		uint256 marketID,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) external onlyWhenActive(marketID) onlyWhitelisted returns (uint256 outcomeTokensBought) {
		return
			TradingManagerLib.buyOutcomeTokens(
				s,
				marketID,
				investmentAmount,
				outcomeIndex,
				minOutcomeTokensToBuy,
				buyer
			);
	}

	function sellOutcomeTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	) external onlyWhenActive(marketID) onlyWhitelisted returns (uint256 outcomeTokensSold) {
		return
			TradingManagerLib.sellOutcomeTokens(
				s,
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
		bytes32 questionID,
		uint256 outcomeSlotCount
	) external onlyWhitelisted returns (uint256 marketID, address marketAddress) {
		return MarketManagerLib.createMarket(s, collateralToken, collateralAmount, fee, questionID, outcomeSlotCount);
	}

	function closeMarket(uint256 outcomeIndex, uint256 marketID) external onlyWhenActive(marketID) onlyWhitelisted {
		MarketManagerLib.closeMarket(s, outcomeIndex, marketID);
	}

	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIDs
	) external onlyWhitelisted returns (uint256[] memory marketIDs) {
		return MarketManagerLib.createMultiBinaryMarket(s, collateralToken, collateralAmount, fee, questionIDs);
	}

	function closeMultiBinaryMarket(Structs.ClosingMarketData[] memory marketsToClose) external onlyWhitelisted {
		MarketManagerLib.closeMultiBinaryMarket(s, marketsToClose);
	}

	function claimRewards(
		uint256 marketID,
		uint256 outcomeIndex,
		address user
	) external onlyWhenClosed(marketID) notZeroAddress(user) {
		RewardsManagerLib.claimRewards(s, marketID, outcomeIndex, user);
	}

	function setVault(address newVault) external onlyOwner {
		address oldVault = address(s.vault);
		s.vault = IVault(newVault);

		s.conditionalTokens.setApprovalForAll(newVault, true);
		IERC20(s.pointsAddress).approve(newVault, type(uint256).max);

		emit Events.VaultSet(oldVault, address(s.vault));
	}

	function setWhitelistContract(address _whitelistAddress) external onlyOwner {
		s.whitelist = IWhitelist(_whitelistAddress);
	}

	function markets(uint256 marketID) external view returns (Structs.Market memory) {
		return s.markets[marketID];
	}

	function whitelist() external view returns (address) {
		return address(s.whitelist);
	}

	function VAULT_CONTRACT() external view returns (address) {
		return address(s.vault);
	}

	function getMarketUsers(uint256 marketID) external view returns (address[] memory) {
		return s.markets[marketID].users;
	}

	function getPositionIDs(uint256 marketID) external view returns (uint256[] memory) {
		return s.markets[marketID].positionIDs;
	}

	function getFPMM(uint256 marketID) external view returns (IFixedProductMarketMaker) {
		return UtilsLib.getFPMM(s, marketID);
	}

	function getOutcomePrices(uint256 marketID) external view returns (uint256[] memory) {
		return UtilsLib.getOutcomePrices(s, marketID);
	}

	function calculateSharesBuyAmount(
		uint256 marketID,
		uint256 outcomeIndex,
		uint256 amount
	) external view notZeroAmount(amount) returns (uint256) {
		return UtilsLib.calculateSharesBuyAmount(s, marketID, outcomeIndex, amount);
	}

	function calcReturnAmountForTokens(
		uint256 marketID,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) external view returns (uint256) {
		return TradingManagerLib.calcReturnAmountForTokens(s, marketID, outcomeTokensToSell, outcomeIndex);
	}

	function _authorizeUpgrade(address newImplementation) internal override(ERC1155ReceiverSupporter) onlyOwner {}
}
