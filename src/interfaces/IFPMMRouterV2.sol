// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Events} from "./Events.sol";
import {Structs} from "./Structs.sol";
import {Errors} from "./Errors.sol";

interface IFPMMRouterV2 is Events, Structs, Errors {
	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external returns (uint256 sharesMinted);

	function removeLiquidity(uint256 marketId, uint256 sharesToBurn) external;

	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address user
	) external;

	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	) external returns (uint256 outcomeTokensBought);

	function sellOutcomeTokens(
		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell,
		address seller
	) external returns (uint256 outcomeTokensSold);

	function setWhitelistContract(address _whitelistAddress) external;
	function setRewarder(address newRewarder) external;

	function getOutcomePrices(
		uint256 marketId
	) external view returns (uint256[] memory);

	function getMarketAddress(
		uint256 marketId
	) external view returns (address marketAddress);

	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32 questionId,
		uint256 outcomeSlotCount
	) external returns (uint256 marketId);

	function closeMarket(
		bytes32 questionId,
		uint256 outcomeIndex,
		uint256 marketId
	) external;

	function withdrawMarketFees(
		uint256 marketId
	) external returns (uint256 feeAmount);

	function calculateSharesBuyAmount(
		uint256 marketId,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256);
}
