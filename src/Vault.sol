// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

/* ====== EXTERNAL IMPORTS ====== */
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

/* ====== INTERFACES IMPORTS ====== */
import {IWAVAX} from "src/interfaces/external/IWAVAX.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/* ====== LIBRARIES IMPORTS ====== */
import {VaultStorage, UserData} from "src/libraries/Storages/VaultStorage.sol";
import {Base} from "src/Base.sol";

contract Vault is IVault, Base {
	using SafeERC20 for IERC20;

	/* ======== MODIFIERS ======== */
	// TODO: remove this into BASE.SOL
	modifier notInsufficientAmount(uint256 actualAmount, uint256 minExpectedAmount) {
		if (actualAmount < minExpectedAmount) {
			revert InsufficientAmount(actualAmount, minExpectedAmount);
		}
		_;
	}

	modifier tokenDoesNotExist(address token) {
		if (_isTokenExists(token)) revert TokenAlreadyExists();
		_;
	}

	/* ======== CONSTRUCTOR AND INIT ======== */
	constructor() {}

	function initialize(
		address initialOwner,
		address _addressesProvider
	) public notZeroAddress(initialOwner) notZeroAddress(_addressesProvider) initializer {
		__Ownable_init(initialOwner);
		__UUPSUpgradeable_init();
		__ReentrancyGuard_init();
		__Pausable_init();

		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		_setAddressesProvider(_addressesProvider);
		IAddressesProvider addressesProvider = IAddressesProvider(_addressesProvider);
		IConditionalTokens conditionalTokens = IConditionalTokens(
			addressesProvider.getConditionalTokens()
		);

		address router = addressesProvider.getRouter();

		conditionalTokens.setApprovalForAll(router, true);

		emit VaultInitialized(msg.sender, _addressesProvider);
	}

	/* ======== EXTERNAL/PUBLIC ======== */
	function deposit(
		uint256 amount,
		address tokenAddress
	)
		external
		notZeroAddress(tokenAddress)
		notZeroAmount(amount)
		notInsufficientAmount(IERC20(tokenAddress).balanceOf(msg.sender), amount)
		whenNotPaused
		nonReentrant
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[tokenAddress] += amount;

		IERC20(tokenAddress).safeTransferFrom(msg.sender, address(this), amount);

		emit Deposited(msg.sender, tokenAddress, amount);
	}

	function withdraw(
		uint256 amount,
		address tokenAddress
	)
		external
		notZeroAddress(tokenAddress)
		notZeroAmount(amount)
		notInsufficientAmount(balanceOf(msg.sender, tokenAddress), amount)
		whenNotPaused
		nonReentrant
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[tokenAddress] -= amount;

		IERC20(tokenAddress).safeTransfer(msg.sender, amount);

		emit Withdrawn(msg.sender, tokenAddress, amount);
	}

	function withdrawNative(
		uint256 amount
	) external notZeroAmount(amount) whenNotPaused nonReentrant {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		IAddressesProvider addressesProvider = _getAddressesProvider();
		address wAvax = addressesProvider.getwAvaxAddress();

		require(
			balanceOf(msg.sender, wAvax) >= amount,
			InsufficientAmount(balanceOf(msg.sender, wAvax), amount)
		);

		userData.balances[wAvax] -= amount;

		IWAVAX(wAvax).withdraw(amount);

		(bool success, ) = msg.sender.call{value: amount}("");
		require(success, TransferFailed());

		emit Withdrawn(msg.sender, wAvax, amount);
	}

	/* ======== ADMIN ======== */
	function decreaseBalancesOnBuy(
		address user,
		address to,
		address tokenAddress,
		uint256 tokensAmount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	)
		external
		notZeroAddress(user)
		notZeroAddress(tokenAddress)
		notZeroAmount(outcomeTokensAmount)
		notInsufficientAmount(balanceOf(user, tokenAddress), tokensAmount)
		whenNotPaused
		onlyWhitelisted
		nonReentrant
		returns (uint256)
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];
		uint256[32] storage userOutcomeTokens = userData.outcomeTokens[marketID];

		userData.balances[tokenAddress] -= tokensAmount;
		userOutcomeTokens[outcomeTokenIndex] += outcomeTokensAmount;

		IERC20(tokenAddress).safeTransfer(to, tokensAmount);

		emit BalancesDecreasedOnBuy(
			user,
			to,
			tokenAddress,
			tokensAmount,
			outcomeTokensAmount,
			marketID,
			outcomeTokenIndex
		);

		return tokensAmount;
	}

	function increaseBalancesOnSell(
		address user,
		address tokenAddress,
		uint256 tokensAmount,
		uint256 outcomeTokensAmount,
		uint256 marketID,
		uint256 outcomeTokenIndex
	)
		external
		notZeroAddress(user)
		notZeroAddress(tokenAddress)
		notZeroAmount(tokensAmount)
		notZeroAmount(outcomeTokensAmount)
		whenNotPaused
		onlyWhitelisted
		nonReentrant
		returns (uint256)
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];
		uint256[32] storage userOutcomeTokens = userData.outcomeTokens[marketID];

		require(
			userOutcomeTokens[outcomeTokenIndex] >= outcomeTokensAmount,
			InsufficientAmount(userOutcomeTokens[outcomeTokenIndex], outcomeTokensAmount)
		);

		userData.balances[tokenAddress] += tokensAmount;

		userOutcomeTokens[outcomeTokenIndex] -= outcomeTokensAmount;

		IERC20(tokenAddress).safeTransferFrom(msg.sender, address(this), tokensAmount);

		emit BalancesIncreasedOnSell(
			user,
			tokenAddress,
			tokensAmount,
			outcomeTokensAmount,
			marketID,
			outcomeTokenIndex
		);

		return tokensAmount;
	}

	function emergencyWithdraw() external onlyOwner whenPaused {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		address[] storage tokenAddresses = vs.tokenAddresses;

		address token = address(0);
		uint256 totalTokenBalance = 0;

		for (uint256 i = 0; i < tokenAddresses.length; i++) {
			token = tokenAddresses[i];

			totalTokenBalance = IERC20(token).balanceOf(address(this));

			IERC20(token).safeTransfer(msg.sender, totalTokenBalance);

			emit EmergencyWithdrawn(msg.sender, totalTokenBalance);
		}
	}

	function transferOutcomeTokens(
		address to,
		uint256 positionID,
		uint256 outcomeTokensAmount
	) external notZeroAmount(outcomeTokensAmount) whenNotPaused onlyWhitelisted {
		IAddressesProvider addressesProvider = _getAddressesProvider();
		IConditionalTokens conditionalTokens = IConditionalTokens(
			addressesProvider.getConditionalTokens()
		);

		conditionalTokens.safeTransferFrom(address(this), to, positionID, outcomeTokensAmount, "");
	}

	function increaseUserPointsBalance(
		address user,
		uint256 amount
	) external notZeroAddress(user) notZeroAmount(amount) whenNotPaused onlyWhitelisted {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];

		IAddressesProvider addressesProvider = _getAddressesProvider();
		address points = addressesProvider.getPointsAddress();

		userData.balances[points] += amount;

		emit UserBalanceIncreased(msg.sender, user, amount);
	}

	function decreaseUserPointsBalance(
		address user,
		uint256 amount
	) external notZeroAddress(user) notZeroAmount(amount) whenNotPaused onlyWhitelisted {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];

		IAddressesProvider addressesProvider = _getAddressesProvider();
		address points = addressesProvider.getPointsAddress();

		require(
			balanceOf(user, points) >= amount,
			InsufficientAmount(balanceOf(user, points), amount)
		);

		userData.balances[points] -= amount;

		emit UserBalanceDecreased(msg.sender, user, amount);
	}

	function addNewToken(
		address token
	) external notZeroAddress(token) tokenDoesNotExist(token) onlyWhitelisted {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();

		vs.tokenAddresses.push(token);

		emit NewTokenAdded(msg.sender, token);
	}

	function removeTokenFromList(
		address token
	) external notZeroAddress(token) onlyWhitelisted returns (address removedToken) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		uint256 length = vs.tokenAddresses.length;

		for (uint256 i = 0; i < length; i++) {
			if (vs.tokenAddresses[i] == token) {
				removedToken = vs.tokenAddresses[i];
				vs.tokenAddresses[i] = vs.tokenAddresses[length - 1];
				vs.tokenAddresses.pop();

				break;
			}
		}

		return removedToken;
	}

	function setAddressesProvider(
		address _addressesProvider
	) external onlyWhitelisted notZeroAddress(_addressesProvider) {
		_setAddressesProvider(_addressesProvider);
	}

	function getAddressesProvider() external view returns (address) {
		return BaseStorage.getBaseStorage().addressesProvider;
	}

	function pause() external onlyOwner {
		_pause();
	}

	function unpause() external onlyOwner {
		_unpause();
	}

	/* ======== VIEW ======== */
	function balanceOf(
		address user,
		address tokenAddress
	) public view notZeroAddress(user) notZeroAddress(tokenAddress) returns (uint256 amount) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];

		amount = userData.balances[tokenAddress];
	}

	function getUserMarketOutcomeTokens(
		address user,
		uint256 marketID
	) external view notZeroAddress(user) returns (uint256[32] memory outcomeTokens) {
		outcomeTokens = VaultStorage.getVaultStorage().usersData[user].outcomeTokens[marketID];
	}

	function getAllTokenAddresses() external view returns (address[] memory tokenAddresses) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		tokenAddresses = vs.tokenAddresses;
	}

	function _isTokenExists(
		address token
	) internal view notZeroAddress(token) returns (bool success) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();

		for (uint256 i = 0; i < vs.tokenAddresses.length; i++) {
			if (vs.tokenAddresses[i] == token) {
				return true;
			}
		}

		return false;
	}

	receive() external payable whenNotPaused {
		IAddressesProvider addressesProvider = _getAddressesProvider();
		address wAvax = addressesProvider.getwAvaxAddress();

		if (msg.sender == wAvax) return;

		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[wAvax] += msg.value;
		IWAVAX(wAvax).deposit{value: msg.value}();

		emit Deposited(msg.sender, wAvax, msg.value);
	}

	function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
