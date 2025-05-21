// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IFixedProductMarketMaker {
	function addFunding(
		uint256 addedFunds,
		uint256[] calldata distributionHint
	) external;
	function removeFunding(uint256 sharesToBurn) external;
	function buy(
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy
	) external;
	function sell(
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell
	) external;
	function calcBuyAmount(
		uint256 investmentAmount,
		uint256 outcomeIndex
	) external view returns (uint256);
	function calcSellAmount(
		uint256 returnAmount,
		uint256 outcomeIndex
	) external view returns (uint256);
	function balanceOf(address account) external view returns (uint256);
	function withdrawFees(address account) external;
	function feesWithdrawableBy(
		address account
	) external view returns (uint256);
	function getPoolBalances() external view returns (uint256[] memory);
}
