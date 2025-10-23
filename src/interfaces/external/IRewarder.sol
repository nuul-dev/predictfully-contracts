// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

interface IRewarder {
	/* ======== ERRORS ======== */
	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();
	error FailedToDeposit();
	error TimeNotElapsed();
	error NotInWhitelist();
	error AddressToRemoveNotFound();
	error InvalidOptionsAmount();

	/* ======== EVENTS ======== */
	event Deposit(address indexed user, uint256 amount);
	event Withdraw(address indexed addressUser, uint256 amount);
	event WithdrawToUserBalance(address indexed addressUser, uint256 amount);

	event RemoveFromAllUsers(address indexed caller, address indexed user);
	event RemoveFromWhitelist(address indexed caller, address indexed user);
	event AddToWhitelist(address indexed caller, address indexed user);

	event SetNewBaseReward(
		address indexed caller,
		uint256 oldBaseReward,
		uint256 newBaseReward
	);
	event SetNewDailyBonus(
		address indexed caller,
		uint256 oldDailyBonus,
		uint256 newDailyBonus
	);
	event SetNewMaxStreak(
		address indexed caller,
		uint256 oldMaxStreak,
		uint256 newMaxStreak
	);
	event SetNewRouterAddress(
		address indexed caller,
		address indexed oldRouter,
		address indexed newRouter
	);
	event SetNewConditionalTokens(
		address indexed caller,
		address indexed oldConditionalTokens,
		address indexed newConditionalTokens
	);

	event ClaimDailyReward(
		address indexed user,
		uint256 timestamp,
		uint256 amount
	);
	event IncreaseUserBalance(
		address indexed caller,
		address indexed to,
		uint256 amount
	);
	event DecreaseUserBalance(
		address indexed caller,
		address indexed to,
		uint256 amount
	);

	/* ======== STRUCTS ======== */

	struct UserData {
		address userAddress;
		uint256 balance;
		bool firstPointsOnVault;
		uint256[] marketIDs;
		mapping(uint256 => uint256[10]) outcomeTokens;
	}

	struct UserRewardData {
		uint256 lastClaimDailyRewardTimestamp;
		uint256 streak;
	}

	struct UserOnMarketData {
		address userAddress;
		uint256 balance;
		uint256 marketID;
		uint256[] outcomeTokens;
	}

	/* ======== FUNCTIONS ======== */
	function decreaseBalancesOnBuy(
		address from,
		address tokenAddress,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function increaseBalancesOnSell(
		address to,
		address tokenAddress,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function transferOutcomeTokens(
		uint256 positionID,
		uint256 outcomeTokensAmount
	) external;

	function deposit(uint256 amount) external;

	function withdraw(uint256 amount) external;

	function withdrawToUserBalance(address to, uint256 amount) external;

	function claimDailyReward(address user) external returns (bool);

	function addToWhitelist(address adminAddress) external;

	function removeFromWhitelist(address deleteUser) external;

	function setBaseReward(uint256 _baseReward) external;

	function setDailyBonus(uint256 _dailyBonus) external;

	function setMaxStreak(uint256 _maxStreak) external;

	function setConditionalTokens(address _conditionalTokens) external;

	function setRouterAddress(address _router) external;

	function balanceOf(address user) external view returns (uint256 amount);

	function removeFromAllUsers(address user) external;

	function getUserMarketOutcomeTokens(
		address user,
		uint256 marketID
	) external view returns (uint256[10] memory outcomeTokens);
}
