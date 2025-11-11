// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

/* ====== EXTERNAL IMPORTS ====== */
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {PausableUpgradeable} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";

import {ERC1155ReceiverSupporter} from "helpers/src/ERC1155ReceiverSupporter.sol";
import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";

/* ====== INTERFACES IMPORTS ====== */
import {IWAVAX} from "src/interfaces/external/IWAVAX.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IERC1155} from "@openzeppelin/contracts/interfaces/IERC1155.sol";

/* ====== LIBRARIES IMPORTS ====== */
import {VaultStorage, UserData} from "src/libraries/Storages/VaultStorage.sol";

contract Vault is IVault, ERC1155ReceiverSupporter, PausableUpgradeable {
	using SafeERC20 for IERC20;

	/* ======== STATES ======== */
	IERC1155 public immutable CONDITIONAL_TOKENS;
	IWhitelist public immutable WHITELIST;

	address public immutable WAVAX;
	address public immutable POINTS;

	/* ======== MODIFIERS ======== */
	modifier notZeroAmount(uint256 amount) {
		if (amount == 0) revert ZeroAmount();
		_;
	}

	modifier notInsufficientAmount(uint256 actualAmount, uint256 minExpectedAmount) {
		if (actualAmount < minExpectedAmount) {
			revert InsufficientAmount(actualAmount, minExpectedAmount);
		}
		_;
	}

	modifier onlyWhitelisted() {
		if (!WHITELIST.isWhitelisted(msg.sender)) {
			revert IWhitelist.NotWhitelisted();
		}
		_;
	}

	modifier notZeroAddress(address _address) {
		if (_address == address(0)) revert ZeroAddress();
		_;
	}

	modifier tokenDoesNotExist(address token) {
		if (_isTokenExists(token)) revert TokenAlreadyExists();
		_;
	}

	/* ======== CONSTRUCTOR AND INIT ======== */
	constructor(address _whitelist, address _conditionalTokens, address _points, address _wAvax) {
		WHITELIST = IWhitelist(_whitelist);
		CONDITIONAL_TOKENS = IERC1155(_conditionalTokens);

		POINTS = _points;
		WAVAX = _wAvax;

		_disableInitializers();
	}

	function initialize(address initialOwner, address _router) public notZeroAddress(initialOwner) initializer {
		__Ownable_init(initialOwner);
		__UUPSUpgradeable_init();

		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();

		vs.router = _router;

		CONDITIONAL_TOKENS.setApprovalForAll(vs.router, true);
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
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[tokenAddress] -= amount;

		IERC20(tokenAddress).safeTransfer(msg.sender, amount);

		emit Withdrawn(msg.sender, tokenAddress, amount);
	}

	function withdrawNative(
		uint256 amount
	) external notZeroAmount(amount) notInsufficientAmount(balanceOf(msg.sender, WAVAX), amount) whenNotPaused {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[WAVAX] -= amount;

		IWAVAX(WAVAX).withdraw(amount);

		(bool success, ) = msg.sender.call{value: amount}("");
		if (!success) revert TransferFailed();

		emit Withdrawn(msg.sender, address(0), amount);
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
		returns (uint256)
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];
		uint256[32] storage userOutcomeTokens = userData.outcomeTokens[marketID];

		if (userOutcomeTokens[outcomeTokenIndex] < outcomeTokensAmount) {
			revert InsufficientAmount(userOutcomeTokens[outcomeTokenIndex], outcomeTokensAmount);
		}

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
		CONDITIONAL_TOKENS.safeTransferFrom(address(this), to, positionID, outcomeTokensAmount, "");
	}

	function increaseUserPointsBalance(
		address user,
		uint256 amount
	) external notZeroAddress(user) notZeroAmount(amount) whenNotPaused onlyWhitelisted {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];

		userData.balances[POINTS] += amount;

		emit UserBalanceIncreased(msg.sender, user, amount);
	}

	function decreaseUserPointsBalance(
		address user,
		uint256 amount
	)
		external
		notZeroAddress(user)
		notZeroAmount(amount)
		notInsufficientAmount(balanceOf(user, POINTS), amount)
		whenNotPaused
		onlyWhitelisted
	{
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[user];

		userData.balances[POINTS] -= amount;

		emit UserBalanceDecreased(msg.sender, user, amount);
	}

	function addNewToken(address token) external notZeroAddress(token) tokenDoesNotExist(token) onlyWhitelisted {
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

	function setRouterAddress(address _router) external onlyOwner notZeroAddress(_router) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();

		address oldRouter = vs.router;

		vs.router = _router;

		emit RouterUpdated(msg.sender, oldRouter, _router);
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

	function getRouterAddress() public view returns (address) {
		return VaultStorage.getVaultStorage().router;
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

	function _isTokenExists(address token) internal view notZeroAddress(token) returns (bool success) {
		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();

		for (uint256 i = 0; i < vs.tokenAddresses.length; i++) {
			if (vs.tokenAddresses[i] == token) {
				return true;
			}
		}

		return false;
	}

	receive() external payable whenNotPaused {
		if (msg.sender == WAVAX) return;

		VaultStorage.VaultData storage vs = VaultStorage.getVaultStorage();
		UserData storage userData = vs.usersData[msg.sender];

		userData.balances[WAVAX] += msg.value;
		IWAVAX(WAVAX).deposit{value: msg.value}();

		emit Deposited(msg.sender, WAVAX, msg.value);
	}

	function _authorizeUpgrade(address newImplementation) internal override(ERC1155ReceiverSupporter) onlyOwner {}
}
