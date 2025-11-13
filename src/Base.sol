// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IWhitelist} from "helpers/src/interfaces/IWhitelist.sol";
import {IVault} from "src/interfaces/Vault/IVault.sol";
import {IConditionalTokens} from "src/interfaces/external/IConditionalTokens.sol";
import {
	IFixedProductMarketMakerFactory
} from "./interfaces/external/IFixedProductMarketMakerFactory.sol";
import {IAddressesProvider} from "src/interfaces/misc/IAddressesProvider.sol";
import {
	OwnableUpgradeable
} from "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin-contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {IERC1155Receiver} from "@openzeppelin/contracts/token/ERC1155/IERC1155Receiver.sol";
import {
	PausableUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/PausableUpgradeable.sol";
import {
	ReentrancyGuardUpgradeable
} from "@openzeppelin-contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";

library BaseStorage {
	struct Storage {
		address addressesProvider;
	}

	bytes32 private constant BASE_STORAGE_LOCATION =
		0x64b5b0d0a4a8af18e7f085c8ab876e567869a4381b04891c2b0379a546db438f;

	function getBaseStorage() internal pure returns (Storage storage $) {
		assembly {
			$.slot := BASE_STORAGE_LOCATION
		}
	}
}

abstract contract Base is
	OwnableUpgradeable,
	UUPSUpgradeable,
	IERC1155Receiver,
	PausableUpgradeable,
	ReentrancyGuardUpgradeable
{
	uint256[30] private __gap;

	error ZeroAddress();
	error ZeroAmount();
	error NotWhitelisted();
	error InsufficientAmount(uint256 actualAmount, uint256 minExpectedAmount);
	error TransferFailed();

	event AddressesProviderSet(address indexed oldProvider, address indexed newProvider);

	modifier onlyWhitelisted() {
		IAddressesProvider provider = _getAddressesProvider();
		IWhitelist whitelist = IWhitelist(provider.getWhitelist());

		require((whitelist.isWhitelisted(msg.sender)), NotWhitelisted());
		_;
	}

	modifier notZeroAddress(address _address) {
		require((_address != address(0)), ZeroAddress());
		_;
	}

	modifier notZeroAmount(uint256 amount) {
		require((amount > 0), ZeroAmount());
		_;
	}

	modifier notInsufficientAmount(uint256 actualAmount, uint256 minExpectedAmount) {
		require(
			actualAmount >= minExpectedAmount,
			InsufficientAmount(actualAmount, minExpectedAmount)
		);
		_;
	}

	constructor() {
		_disableInitializers();
	}

	function initialize(address _owner) public virtual initializer {
		__Ownable_init(_owner);
		__UUPSUpgradeable_init();
		__ReentrancyGuard_init();
		__Pausable_init();
	}

	/* ======== EXTERNAL/PUBLIC ======== */

	function onERC1155Received(
		address /*operator*/,
		address /*from*/,
		uint256 /*id*/,
		uint256 /*value*/,
		bytes calldata /*data*/
	) public pure override returns (bytes4) {
		return this.onERC1155Received.selector;
	}

	function onERC1155BatchReceived(
		address /*operator*/,
		address /*from*/,
		uint256[] calldata /*ids*/,
		uint256[] calldata /*values*/,
		bytes calldata /*data*/
	) public pure override returns (bytes4) {
		return this.onERC1155BatchReceived.selector;
	}

	/* ======== INTERNAL ======== */

	function supportsInterface(bytes4 interfaceId) public pure override returns (bool) {
		return interfaceId == type(IERC1155Receiver).interfaceId || interfaceId == 0x01ffc9a7; // ERC165 interface ID
	}
	function _authorizeUpgrade(address newImplementation) internal virtual override onlyOwner {}

	function _getAddressesProvider() internal view returns (IAddressesProvider) {
		return IAddressesProvider(BaseStorage.getBaseStorage().addressesProvider);
	}

	function _setAddressesProvider(
		address _addressesProvider
	) internal notZeroAddress(_addressesProvider) {
		address oldProvider = BaseStorage.getBaseStorage().addressesProvider;
		BaseStorage.getBaseStorage().addressesProvider = _addressesProvider;
		emit AddressesProviderSet(oldProvider, _addressesProvider);
	}
}
