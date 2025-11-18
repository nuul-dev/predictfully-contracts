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
import {VaultStorage, UserData} from "src/libraries/storages/VaultStorage.sol";
import {Base} from "src/Base.sol";

contract Vault is IVault, Base {
	using SafeERC20 for IERC20;

	/* ======== MODIFIERS ======== */

	modifier tokenDoesNotExist(address token) {
		require(!(_isTokenExists(token)), TokenAlreadyExists());
		_;
	}

	modifier isTokenWhitelisted(address token) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		address[] memory tokenAddresses = vs.tokenAddresses;
		bool tokenFound = false;

		for (uint256 i = 0; i < tokenAddresses.length; i++) {
			if (tokenAddresses[i] == token) {
				tokenFound = true;
				break;
			}
		}
		require(tokenFound, TokenNotFound());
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
		isTokenWhitelisted(tokenAddress)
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

		uint256 userBalance = userData.balances[wAvax];
		require(userBalance >= amount, InsufficientAmount(userBalance, amount));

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
		uint256 sharesAmount,
		uint256 marketID,
		uint256 optionID
	)
		external
		notZeroAddress(user)
		notZeroAddress(tokenAddress)
		notZeroAmount(sharesAmount)
		notInsufficientAmount(balanceOf(user, tokenAddress), tokensAmount)
		whenNotPaused
		onlyWhitelisted
		nonReentrant
		returns (uint256)
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];
		uint256[32] storage userShares = userData.shares[marketID];

		userData.balances[tokenAddress] -= tokensAmount;
		userShares[optionID] += sharesAmount;

		IERC20(tokenAddress).safeTransfer(to, tokensAmount);

		emit BalancesDecreasedOnBuy(
			user,
			to,
			tokenAddress,
			tokensAmount,
			sharesAmount,
			marketID,
			optionID
		);

		return tokensAmount;
	}

	function increaseBalancesOnSell(
		address user,
		address tokenAddress,
		uint256 tokensAmount,
		uint256 sharesAmount,
		uint256 marketID,
		uint256 optionID
	)
		external
		notZeroAddress(user)
		notZeroAddress(tokenAddress)
		notZeroAmount(tokensAmount)
		notZeroAmount(sharesAmount)
		whenNotPaused
		onlyWhitelisted
		nonReentrant
		returns (uint256)
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];
		uint256[32] storage userShares = userData.shares[marketID];

		require(
			userShares[optionID] >= sharesAmount,
			InsufficientAmount(userShares[optionID], sharesAmount)
		);

		userData.balances[tokenAddress] += tokensAmount;

		userShares[optionID] -= sharesAmount;

		IERC20(tokenAddress).safeTransferFrom(msg.sender, address(this), tokensAmount);

		emit BalancesIncreasedOnSell(
			user,
			tokenAddress,
			tokensAmount,
			sharesAmount,
			marketID,
			optionID
		);

		return tokensAmount;
	}

	function emergencyWithdraw(address[] memory tokensToWithdraw) external onlyOwner whenPaused {
		for (uint256 i = 0; i < tokensToWithdraw.length; i++) {
			IERC20 token = IERC20(tokensToWithdraw[i]);
			uint256 totalTokenBalance = token.balanceOf(address(this));

			if (totalTokenBalance == 0) continue;
			token.safeTransfer(msg.sender, totalTokenBalance);

			emit EmergencyWithdrawn(tokensToWithdraw[i], totalTokenBalance);
		}
	}

	function transferShares(
		address to,
		uint256 positionID,
		uint256 sharesAmount
	) external notZeroAddress(to) notZeroAmount(sharesAmount) whenNotPaused onlyWhitelisted {
		IAddressesProvider addressesProvider = _getAddressesProvider();
		IConditionalTokens conditionalTokens = IConditionalTokens(
			addressesProvider.getConditionalTokens()
		);

		conditionalTokens.safeTransferFrom(address(this), to, positionID, sharesAmount, "");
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
		uint256 userBalance = balanceOf(user, points);

		require(userBalance >= amount, InsufficientAmount(userBalance, amount));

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
		address tokenToRemove
	) external notZeroAddress(tokenToRemove) onlyWhitelisted returns (address) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		address[] storage tokenAddresses = vs.tokenAddresses;
		uint256 length = tokenAddresses.length;

		for (uint256 i = 0; i < length; i++) {
			if (tokenAddresses[i] != tokenToRemove) continue;

			tokenAddresses[i] = tokenAddresses[length - 1];
			tokenAddresses.pop();

			emit TokenRemoved(msg.sender, tokenToRemove);
			return tokenToRemove;
		}

		revert TokenNotFound();
	}

	function setAddressesProvider(
		address _addressesProvider
	) external onlyWhitelisted notZeroAddress(_addressesProvider) {
		_setAddressesProvider(_addressesProvider);
	}

	function getAddressesProvider() external view returns (address) {
		return address(_getAddressesProvider());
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
		amount = VaultStorage.getVaultStorage().usersData[user].balances[tokenAddress];
	}

	function getUserMarketShares(
		address user,
		uint256 marketID
	) external view notZeroAddress(user) returns (uint256[32] memory shares) {
		shares = VaultStorage.getVaultStorage().usersData[user].shares[marketID];
	}

	function getAllTokenAddresses() external view returns (address[] memory tokenAddresses) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		tokenAddresses = vs.tokenAddresses;
	}

	function _isTokenExists(
		address token
	) internal view notZeroAddress(token) returns (bool success) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		address[] memory tokenAddresses = vs.tokenAddresses;

		for (uint256 i = 0; i < tokenAddresses.length; i++) {
			if (tokenAddresses[i] == token) {
				return true;
			}
		}

		return false;
	}

	receive() external payable whenNotPaused {
		IAddressesProvider addressesProvider = _getAddressesProvider();
		address wAvax = addressesProvider.getwAvaxAddress();

		if (msg.sender == wAvax) return;

		_depositNative();
	}

	function _depositNative() internal nonReentrant {
		IAddressesProvider addressesProvider = _getAddressesProvider();
		address wAvax = addressesProvider.getwAvaxAddress();

		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[wAvax] += msg.value;
		IWAVAX(wAvax).deposit{value: msg.value}();

		emit Deposited(msg.sender, wAvax, msg.value);
	}

	function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
