// SPDX-License-IDentifier: MIT
pragma solidity ^0.8.27;

import {Base} from "src/Base.sol";
import {IAddressesProviderEvents} from "src/interfaces/misc/IAddressesProviderEvents.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
contract AddressesProvider is IAddressesProvider, OwnableUpgradeable {
	address public whitelist;
	address public vault;
	address public router;
	address public rewarder;
	address public conditionalTokens;
	address public factory;
	address public pointsAddress;
	address public wAvax;

	function initialize(
		address _owner,
		address _whitelist,
		address _vault,
		address _router,
		address _conditionalTokens,
		address _factory,
		address _pointsAddress,
		address _wAvax
	) public initializer {
		super.initialize(_owner);

		whitelist = _whitelist;
		vault = _vault;
		router = _router;
		conditionalTokens = _conditionalTokens;
		factory = _factory;
		pointsAddress = _pointsAddress;
		wAvax = _wAvax;

		emit AddressesProviderInitialized(
			_owner,
			_whitelist,
			_vault,
			_router,
			_conditionalTokens,
			_factory,
			_pointsAddress,
			_wAvax
		);
	}

	function setWhitelist(address _whitelist) external onlyWhitelisted notZeroAddress(_whitelist) {
		address oldWhitelist = whitelist;
		whitelist = _whitelist;
		emit WhitelistSet(oldWhitelist, _whitelist);
	}

	function setVault(address _vault) external onlyWhitelisted notZeroAddress(_vault) {
		address oldVault = vault;
		vault = _vault;
		emit VaultSet(oldVault, _vault);
	}

	function setRouter(address _router) external onlyWhitelisted notZeroAddress(_router) {
		address oldRouter = router;
		router = _router;
		emit RouterSet(oldRouter, _router);
	}

	function setRewarder(address _rewarder) external onlyWhitelisted notZeroAddress(_rewarder) {
		address oldRewarder = rewarder;
		rewarder = _rewarder;
		emit RewarderSet(oldRewarder, _rewarder);
	}

	function setConditionalTokens(
		address _conditionalTokens
	) external onlyWhitelisted notZeroAddress(_conditionalTokens) {
		address oldConditionalTokens = conditionalTokens;
		conditionalTokens = _conditionalTokens;
		emit ConditionalTokensSet(oldConditionalTokens, _conditionalTokens);
	}

	function setFactory(address _factory) external onlyWhitelisted notZeroAddress(_factory) {
		address oldFactory = factory;
		factory = _factory;
		emit FactorySet(oldFactory, _factory);
	}

	function setPointsAddress(
		address _pointsAddress
	) external onlyWhitelisted notZeroAddress(_pointsAddress) {
		address oldPointsAddress = pointsAddress;
		pointsAddress = _pointsAddress;
		emit PointsAddressSet(oldPointsAddress, _pointsAddress);
	}

	function setwAvaxAddress(
		address _wAvaxAddress
	) external onlyWhitelisted notZeroAddress(_wAvaxAddress) {
		address oldwAvax = _wAvaxAddress;
		wAvax = _wAvaxAddress;
		emit wAvaxAddressSet(oldwAvax, _wAvaxAddress);
	}

	function getWhitelist() external view returns (address) {
		return whitelist;
	}

	function getVault() external view returns (address) {
		return vault;
	}

	function getRouter() external view returns (address) {
		return router;
	}

	function getRewarder() external view returns (address) {
		return rewarder;
	}

	function getConditionalTokens() external view returns (address) {
		return conditionalTokens;
	}

	function getFactory() external view returns (address) {
		return factory;
	}

	function getPointsAddress() external view returns (address) {
		return pointsAddress;
	}

	function getwAvaxAddress() external view returns (address) {
		return wAvax;
	}
}
