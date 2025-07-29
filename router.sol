// SPDX-License-Identifier: MIT
pragma solidity <0.9.0 >=0.4.22 ^0.8.20 ^0.8.22 ^0.8.24 ^0.8.27;

// lib/openzeppelin-contracts/contracts/utils/Errors.sol

// OpenZeppelin Contracts (last updated v5.1.0) (utils/Errors.sol)

/**
 * @dev Collection of common custom errors used in multiple contracts
 *
 * IMPORTANT: Backwards compatibility is not guaranteed in future versions of the library.
 * It is recommended to avoid relying on the error API for critical functionality.
 *
 * _Available since v5.1._
 */
library Errors {
	/**
	 * @dev The ETH balance of the account is not enough to perform the operation.
	 */
	error InsufficientBalance(uint256 balance, uint256 needed);

	/**
	 * @dev A call to an address target failed. The target may have reverted.
	 */
	error FailedCall();

	/**
	 * @dev The deployment failed.
	 */
	error FailedDeployment();

	/**
	 * @dev A necessary precompile is missing.
	 */
	error MissingPrecompile(address);
}

// lib/openzeppelin-contracts/contracts/proxy/beacon/IBeacon.sol

// OpenZeppelin Contracts (last updated v5.0.0) (proxy/beacon/IBeacon.sol)

/**
 * @dev This is the interface that {BeaconProxy} expects of its beacon.
 */
interface IBeacon {
	/**
	 * @dev Must return an address that can be used as a delegate call target.
	 *
	 * {UpgradeableBeacon} will check that this address is a contract.
	 */
	function implementation() external view returns (address);
}

// lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol

// OpenZeppelin Contracts (last updated v5.1.0) (utils/introspection/IERC165.sol)

/**
 * @dev Interface of the ERC-165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[ERC].
 *
 * Implementers can declare support of contract interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
	/**
	 * @dev Returns true if this contract implements the interface defined by
	 * `interfaceId`. See the corresponding
	 * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[ERC section]
	 * to learn more about how these ids are created.
	 *
	 * This function call must use less than 30 000 gas.
	 */
	function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

// lib/openzeppelin-contracts/contracts/interfaces/IERC1967.sol

// OpenZeppelin Contracts (last updated v5.0.0) (interfaces/IERC1967.sol)

/**
 * @dev ERC-1967: Proxy Storage Slots. This interface contains the events defined in the ERC.
 */
interface IERC1967 {
	/**
	 * @dev Emitted when the implementation is upgraded.
	 */
	event Upgraded(address indexed implementation);

	/**
	 * @dev Emitted when the admin account has changed.
	 */
	event AdminChanged(address previousAdmin, address newAdmin);

	/**
	 * @dev Emitted when the beacon is changed.
	 */
	event BeaconUpgraded(address indexed beacon);
}

// lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol

// OpenZeppelin Contracts (last updated v5.1.0) (token/ERC20/IERC20.sol)

/**
 * @dev Interface of the ERC-20 standard as defined in the ERC.
 */
interface IERC20 {
	/**
	 * @dev Emitted when `value` tokens are moved from one account (`from`) to
	 * another (`to`).
	 *
	 * Note that `value` may be zero.
	 */
	event Transfer(address indexed from, address indexed to, uint256 value);

	/**
	 * @dev Emitted when the allowance of a `spender` for an `owner` is set by
	 * a call to {approve}. `value` is the new allowance.
	 */
	event Approval(
		address indexed owner,
		address indexed spender,
		uint256 value
	);

	/**
	 * @dev Returns the value of tokens in existence.
	 */
	function totalSupply() external view returns (uint256);

	/**
	 * @dev Returns the value of tokens owned by `account`.
	 */
	function balanceOf(address account) external view returns (uint256);

	/**
	 * @dev Moves a `value` amount of tokens from the caller's account to `to`.
	 *
	 * Returns a boolean value indicating whether the operation succeeded.
	 *
	 * Emits a {Transfer} event.
	 */
	function transfer(address to, uint256 value) external returns (bool);

	/**
	 * @dev Returns the remaining number of tokens that `spender` will be
	 * allowed to spend on behalf of `owner` through {transferFrom}. This is
	 * zero by default.
	 *
	 * This value changes when {approve} or {transferFrom} are called.
	 */
	function allowance(
		address owner,
		address spender
	) external view returns (uint256);

	/**
	 * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
	 * caller's tokens.
	 *
	 * Returns a boolean value indicating whether the operation succeeded.
	 *
	 * IMPORTANT: Beware that changing an allowance with this method brings the risk
	 * that someone may use both the old and the new allowance by unfortunate
	 * transaction ordering. One possible solution to mitigate this race
	 * condition is to first reduce the spender's allowance to 0 and set the
	 * desired value afterwards:
	 * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
	 *
	 * Emits an {Approval} event.
	 */
	function approve(address spender, uint256 value) external returns (bool);

	/**
	 * @dev Moves a `value` amount of tokens from `from` to `to` using the
	 * allowance mechanism. `value` is then deducted from the caller's
	 * allowance.
	 *
	 * Returns a boolean value indicating whether the operation succeeded.
	 *
	 * Emits a {Transfer} event.
	 */
	function transferFrom(
		address from,
		address to,
		uint256 value
	) external returns (bool);
}

// src/interfaces/IFPMMRouter.sol

interface IFPMMRouter {
	struct MarketPrices {
		uint256 marketId;
		uint256[] prices;
	}

	struct Market {
		address marketAddress;
		uint256 marketId;
		uint256[] positionIds;
		bytes32[] conditionIds;
		address[] users;
		bool isClosed;
		bool isPaused;
	}

	event MarketCreated(
		uint256 indexed marketId,
		address market,
		bytes32[] conditionIds
	);
	event LiquidityAdded(
		uint256 indexed marketId,
		uint256 amount,
		uint256 sharesMinted
	);
	event LiquidityRemoved(uint256 indexed marketId, uint256 sharesRemoved);
	event TokensBought(
		uint256 indexed marketId,
		uint256 outcomeIndex,
		uint256 investment,
		uint256 tokensBought
	);
	event TokensSold(
		uint256 indexed marketId,
		uint256 outcomeIndex,
		uint256 tokensSold,
		uint256 returnAmount
	);

	event RewardsClaimed(
		address indexed user,
		uint256 indexed marketId,
		uint256 indexed outcomeIndex,
		uint256 collateralAmount
	);

	event MarketClosed(uint256 indexed marketId, uint256 timestamp);

	error ZeroAddress();
	error ZeroAmount();
	error SlippageTooHigh();
	error MarketDoesNotExist();
	error InvalidQuestionId();
	error InvalidOutcomeSlotCount();
	error InvalidOutcomeIndex();
	error InvalidDistributionHintSum();
	error InvalidDistributionHintLength();
	error ConditionNotResolved();
	error MarketAlreadyClosed();
	error MarketNotClosed();
	error NotInWhitelist();
	error AddressToRemoveNotFound();

	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] calldata distributionHint,
		address collateralToken
	) external returns (uint256 sharesMinted);

	function addToWhitelist(address user) external;

	function removeFromWhitelist(address user) external;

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

	function getOutcomePrices(
		uint256 marketId
	) external view returns (uint256[] memory);

	function getOutcomePrices(
		uint256[] memory marketIds
	) external view returns (MarketPrices[] memory marketPrices);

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

	function setRewarder(address newRewarder) external;
}

// src/interfaces/IFixedProductMarketMakerFactory.sol

interface IFixedProductMarketMakerFactory {
	function createFixedProductMarketMaker(
		address conditionalTokens,
		address collateralToken,
		bytes32[] calldata conditionIds,
		uint256 fee
	) external returns (address);
}

// src/interfaces/IRewarder.sol

interface IRewarder {
	/* ======== ERRORS ======== */
	error ZeroAddress();
	error ZeroAmount();
	error InsufficientBalance();
	error FailedToDeposit();
	error TimeNotElapsed();
	error NotInWhitelist();
	error AddressToRemoveNotFound();

	/* ======== EVENTS ======== */
	event Deposit(address indexed user, uint256 amount);
	event Withdraw(address indexed addressUser, uint256 amount);
	event WithdrawToUserBalance(address indexed addressUser, uint256 amount);
	event ClaimDailyReward(
		address indexed user,
		uint256 timestamp,
		uint256 amount
	);
	event IncreaseBalancesOnSell(
		address indexed from,
		address indexed to,
		uint256 amount
	);
	event DecreaseBalancesOnBuy(
		address indexed from,
		address indexed to,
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
		uint256[] keys;
		mapping(uint256 => uint256) keyIndex;
	}

	struct UserRewardData {
		uint256 lastClaimDailyRewardTimestamp;
		uint256 streak;
		mapping(uint256 => uint256[2]) outcomeTokens;
	}

	/* ======== FUNCTIONS ======== */
	function decreaseBalancesOnBuy(
		address from,
		address to,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketId,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function increaseBalancesOnSell(
		address to,
		uint256 amount,
		uint256 outcomeTokensAmount,
		uint256 marketId,
		uint256 outcomeTokenIndex
	) external returns (uint256);

	function transferOutcomeTokens(
		uint256 positionId,
		uint256 outcomeTokensAmount
	) external;

	function decreaseUserBalance(address user, uint256 amount) external;

	function increaseUserBalance(address user, uint256 amount) external;

	function deposit(uint256 amount) external;

	function withdraw(uint256 amount) external;

	function withdrawToUserBalance(address to, uint256 amount) external;

	function claimDailyReward(address user) external;

	function addToWhitelist(address adminAddress) external;

	function removeFromWhitelist(address deleteUser) external;

	function setBaseReward(uint256 _baseReward) external;

	function setDailyBonus(uint256 _dailyBonus) external;

	function setMaxStreak(uint256 _maxStreak) external;

	function setConditionalTokens(address _conditionalTokens) external;

	function setRouterAddress(address _router) external;

	function balanceOf(address user) external view returns (uint256 amount);

	function getUserMarketOutcomeTokens(
		address user,
		uint256 marketId
	) external view returns (uint256[10] memory outcomeTokens);

	function router() external view returns (address);

	function conditionalTokens() external view returns (address);
}

// lib/openzeppelin-contracts-upgradeable/contracts/proxy/utils/Initializable.sol

// OpenZeppelin Contracts (last updated v5.3.0) (proxy/utils/Initializable.sol)

/**
 * @dev This is a base contract to aid in writing upgradeable contracts, or any kind of contract that will be deployed
 * behind a proxy. Since proxied contracts do not make use of a constructor, it's common to move constructor logic to an
 * external initializer function, usually called `initialize`. It then becomes necessary to protect this initializer
 * function so it can only be called once. The {initializer} modifier provided by this contract will have this effect.
 *
 * The initialization functions use a version number. Once a version number is used, it is consumed and cannot be
 * reused. This mechanism prevents re-execution of each "step" but allows the creation of new initialization steps in
 * case an upgrade adds a module that needs to be initialized.
 *
 * For example:
 *
 * [.hljs-theme-light.nopadding]
 * ```solidity
 * contract MyToken is ERC20Upgradeable {
 *     function initialize() initializer public {
 *         __ERC20_init("MyToken", "MTK");
 *     }
 * }
 *
 * contract MyTokenV2 is MyToken, ERC20PermitUpgradeable {
 *     function initializeV2() reinitializer(2) public {
 *         __ERC20Permit_init("MyToken");
 *     }
 * }
 * ```
 *
 * TIP: To avoid leaving the proxy in an uninitialized state, the initializer function should be called as early as
 * possible by providing the encoded function call as the `_data` argument to {ERC1967Proxy-constructor}.
 *
 * CAUTION: When used with inheritance, manual care must be taken to not invoke a parent initializer twice, or to ensure
 * that all initializers are idempotent. This is not verified automatically as constructors are by Solidity.
 *
 * [CAUTION]
 * ====
 * Avoid leaving a contract uninitialized.
 *
 * An uninitialized contract can be taken over by an attacker. This applies to both a proxy and its implementation
 * contract, which may impact the proxy. To prevent the implementation contract from being used, you should invoke
 * the {_disableInitializers} function in the constructor to automatically lock it when it is deployed:
 *
 * [.hljs-theme-light.nopadding]
 * ```
 * /// @custom:oz-upgrades-unsafe-allow constructor
 * constructor() {
 *     _disableInitializers();
 * }
 * ```
 * ====
 */
abstract contract Initializable {
	/**
	 * @dev Storage of the initializable contract.
	 *
	 * It's implemented on a custom ERC-7201 namespace to reduce the risk of storage collisions
	 * when using with upgradeable contracts.
	 *
	 * @custom:storage-location erc7201:openzeppelin.storage.Initializable
	 */
	struct InitializableStorage {
		/**
		 * @dev Indicates that the contract has been initialized.
		 */
		uint64 _initialized;
		/**
		 * @dev Indicates that the contract is in the process of being initialized.
		 */
		bool _initializing;
	}

	// keccak256(abi.encode(uint256(keccak256("openzeppelin.storage.Initializable")) - 1)) & ~bytes32(uint256(0xff))
	bytes32 private constant INITIALIZABLE_STORAGE =
		0xf0c57e16840df040f15088dc2f81fe391c3923bec73e23a9662efc9c229c6a00;

	/**
	 * @dev The contract is already initialized.
	 */
	error InvalidInitialization();

	/**
	 * @dev The contract is not initializing.
	 */
	error NotInitializing();

	/**
	 * @dev Triggered when the contract has been initialized or reinitialized.
	 */
	event Initialized(uint64 version);

	/**
	 * @dev A modifier that defines a protected initializer function that can be invoked at most once. In its scope,
	 * `onlyInitializing` functions can be used to initialize parent contracts.
	 *
	 * Similar to `reinitializer(1)`, except that in the context of a constructor an `initializer` may be invoked any
	 * number of times. This behavior in the constructor can be useful during testing and is not expected to be used in
	 * production.
	 *
	 * Emits an {Initialized} event.
	 */
	modifier initializer() {
		// solhint-disable-next-line var-name-mixedcase
		InitializableStorage storage $ = _getInitializableStorage();

		// Cache values to avoid duplicated sloads
		bool isTopLevelCall = !$._initializing;
		uint64 initialized = $._initialized;

		// Allowed calls:
		// - initialSetup: the contract is not in the initializing state and no previous version was
		//                 initialized
		// - construction: the contract is initialized at version 1 (no reinitialization) and the
		//                 current contract is just being deployed
		bool initialSetup = initialized == 0 && isTopLevelCall;
		bool construction = initialized == 1 && address(this).code.length == 0;

		if (!initialSetup && !construction) {
			revert InvalidInitialization();
		}
		$._initialized = 1;
		if (isTopLevelCall) {
			$._initializing = true;
		}
		_;
		if (isTopLevelCall) {
			$._initializing = false;
			emit Initialized(1);
		}
	}

	/**
	 * @dev A modifier that defines a protected reinitializer function that can be invoked at most once, and only if the
	 * contract hasn't been initialized to a greater version before. In its scope, `onlyInitializing` functions can be
	 * used to initialize parent contracts.
	 *
	 * A reinitializer may be used after the original initialization step. This is essential to configure modules that
	 * are added through upgrades and that require initialization.
	 *
	 * When `version` is 1, this modifier is similar to `initializer`, except that functions marked with `reinitializer`
	 * cannot be nested. If one is invoked in the context of another, execution will revert.
	 *
	 * Note that versions can jump in increments greater than 1; this implies that if multiple reinitializers coexist in
	 * a contract, executing them in the right order is up to the developer or operator.
	 *
	 * WARNING: Setting the version to 2**64 - 1 will prevent any future reinitialization.
	 *
	 * Emits an {Initialized} event.
	 */
	modifier reinitializer(uint64 version) {
		// solhint-disable-next-line var-name-mixedcase
		InitializableStorage storage $ = _getInitializableStorage();

		if ($._initializing || $._initialized >= version) {
			revert InvalidInitialization();
		}
		$._initialized = version;
		$._initializing = true;
		_;
		$._initializing = false;
		emit Initialized(version);
	}

	/**
	 * @dev Modifier to protect an initialization function so that it can only be invoked by functions with the
	 * {initializer} and {reinitializer} modifiers, directly or indirectly.
	 */
	modifier onlyInitializing() {
		_checkInitializing();
		_;
	}

	/**
	 * @dev Reverts if the contract is not in an initializing state. See {onlyInitializing}.
	 */
	function _checkInitializing() internal view virtual {
		if (!_isInitializing()) {
			revert NotInitializing();
		}
	}

	/**
	 * @dev Locks the contract, preventing any future reinitialization. This cannot be part of an initializer call.
	 * Calling this in the constructor of a contract will prevent that contract from being initialized or reinitialized
	 * to any version. It is recommended to use this to lock implementation contracts that are designed to be called
	 * through proxies.
	 *
	 * Emits an {Initialized} event the first time it is successfully executed.
	 */
	function _disableInitializers() internal virtual {
		// solhint-disable-next-line var-name-mixedcase
		InitializableStorage storage $ = _getInitializableStorage();

		if ($._initializing) {
			revert InvalidInitialization();
		}
		if ($._initialized != type(uint64).max) {
			$._initialized = type(uint64).max;
			emit Initialized(type(uint64).max);
		}
	}

	/**
	 * @dev Returns the highest version that has been initialized. See {reinitializer}.
	 */
	function _getInitializedVersion() internal view returns (uint64) {
		return _getInitializableStorage()._initialized;
	}

	/**
	 * @dev Returns `true` if the contract is currently initializing. See {onlyInitializing}.
	 */
	function _isInitializing() internal view returns (bool) {
		return _getInitializableStorage()._initializing;
	}

	/**
	 * @dev Pointer to storage slot. Allows integrators to override it with a custom storage location.
	 *
	 * NOTE: Consider following the ERC-7201 formula to derive storage locations.
	 */
	function _initializableStorageSlot()
		internal
		pure
		virtual
		returns (bytes32)
	{
		return INITIALIZABLE_STORAGE;
	}

	/**
	 * @dev Returns a pointer to the storage namespace.
	 */
	// solhint-disable-next-line var-name-mixedcase
	function _getInitializableStorage()
		private
		pure
		returns (InitializableStorage storage $)
	{
		bytes32 slot = _initializableStorageSlot();
		assembly {
			$.slot := slot
		}
	}
}

// lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol

// OpenZeppelin Contracts (last updated v5.1.0) (utils/StorageSlot.sol)
// This file was procedurally generated from scripts/generate/templates/StorageSlot.js.

/**
 * @dev Library for reading and writing primitive types to specific storage slots.
 *
 * Storage slots are often used to avoid storage conflict when dealing with upgradeable contracts.
 * This library helps with reading and writing to such slots without the need for inline assembly.
 *
 * The functions in this library return Slot structs that contain a `value` member that can be used to read or write.
 *
 * Example usage to set ERC-1967 implementation slot:
 * ```solidity
 * contract ERC1967 {
 *     // Define the slot. Alternatively, use the SlotDerivation library to derive the slot.
 *     bytes32 internal constant _IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
 *
 *     function _getImplementation() internal view returns (address) {
 *         return StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value;
 *     }
 *
 *     function _setImplementation(address newImplementation) internal {
 *         require(newImplementation.code.length > 0);
 *         StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value = newImplementation;
 *     }
 * }
 * ```
 *
 * TIP: Consider using this library along with {SlotDerivation}.
 */
library StorageSlot {
	struct AddressSlot {
		address value;
	}

	struct BooleanSlot {
		bool value;
	}

	struct Bytes32Slot {
		bytes32 value;
	}

	struct Uint256Slot {
		uint256 value;
	}

	struct Int256Slot {
		int256 value;
	}

	struct StringSlot {
		string value;
	}

	struct BytesSlot {
		bytes value;
	}

	/**
	 * @dev Returns an `AddressSlot` with member `value` located at `slot`.
	 */
	function getAddressSlot(
		bytes32 slot
	) internal pure returns (AddressSlot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns a `BooleanSlot` with member `value` located at `slot`.
	 */
	function getBooleanSlot(
		bytes32 slot
	) internal pure returns (BooleanSlot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns a `Bytes32Slot` with member `value` located at `slot`.
	 */
	function getBytes32Slot(
		bytes32 slot
	) internal pure returns (Bytes32Slot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns a `Uint256Slot` with member `value` located at `slot`.
	 */
	function getUint256Slot(
		bytes32 slot
	) internal pure returns (Uint256Slot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns a `Int256Slot` with member `value` located at `slot`.
	 */
	function getInt256Slot(
		bytes32 slot
	) internal pure returns (Int256Slot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns a `StringSlot` with member `value` located at `slot`.
	 */
	function getStringSlot(
		bytes32 slot
	) internal pure returns (StringSlot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns an `StringSlot` representation of the string storage pointer `store`.
	 */
	function getStringSlot(
		string storage store
	) internal pure returns (StringSlot storage r) {
		assembly ("memory-safe") {
			r.slot := store.slot
		}
	}

	/**
	 * @dev Returns a `BytesSlot` with member `value` located at `slot`.
	 */
	function getBytesSlot(
		bytes32 slot
	) internal pure returns (BytesSlot storage r) {
		assembly ("memory-safe") {
			r.slot := slot
		}
	}

	/**
	 * @dev Returns an `BytesSlot` representation of the bytes storage pointer `store`.
	 */
	function getBytesSlot(
		bytes storage store
	) internal pure returns (BytesSlot storage r) {
		assembly ("memory-safe") {
			r.slot := store.slot
		}
	}
}

// lib/forge-std/src/console.sol

library console {
	address constant CONSOLE_ADDRESS =
		0x000000000000000000636F6e736F6c652e6c6f67;

	function _sendLogPayloadImplementation(bytes memory payload) internal view {
		address consoleAddress = CONSOLE_ADDRESS;
		/// @solidity memory-safe-assembly
		assembly {
			pop(
				staticcall(
					gas(),
					consoleAddress,
					add(payload, 32),
					mload(payload),
					0,
					0
				)
			)
		}
	}

	function _castToPure(
		function(bytes memory) internal view fnIn
	) internal pure returns (function(bytes memory) pure fnOut) {
		assembly {
			fnOut := fnIn
		}
	}

	function _sendLogPayload(bytes memory payload) internal pure {
		_castToPure(_sendLogPayloadImplementation)(payload);
	}

	function log() internal pure {
		_sendLogPayload(abi.encodeWithSignature("log()"));
	}

	function logInt(int256 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(int256)", p0));
	}

	function logUint(uint256 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(uint256)", p0));
	}

	function logString(string memory p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string)", p0));
	}

	function logBool(bool p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bool)", p0));
	}

	function logAddress(address p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(address)", p0));
	}

	function logBytes(bytes memory p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes)", p0));
	}

	function logBytes1(bytes1 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes1)", p0));
	}

	function logBytes2(bytes2 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes2)", p0));
	}

	function logBytes3(bytes3 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes3)", p0));
	}

	function logBytes4(bytes4 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes4)", p0));
	}

	function logBytes5(bytes5 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes5)", p0));
	}

	function logBytes6(bytes6 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes6)", p0));
	}

	function logBytes7(bytes7 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes7)", p0));
	}

	function logBytes8(bytes8 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes8)", p0));
	}

	function logBytes9(bytes9 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes9)", p0));
	}

	function logBytes10(bytes10 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes10)", p0));
	}

	function logBytes11(bytes11 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes11)", p0));
	}

	function logBytes12(bytes12 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes12)", p0));
	}

	function logBytes13(bytes13 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes13)", p0));
	}

	function logBytes14(bytes14 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes14)", p0));
	}

	function logBytes15(bytes15 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes15)", p0));
	}

	function logBytes16(bytes16 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes16)", p0));
	}

	function logBytes17(bytes17 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes17)", p0));
	}

	function logBytes18(bytes18 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes18)", p0));
	}

	function logBytes19(bytes19 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes19)", p0));
	}

	function logBytes20(bytes20 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes20)", p0));
	}

	function logBytes21(bytes21 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes21)", p0));
	}

	function logBytes22(bytes22 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes22)", p0));
	}

	function logBytes23(bytes23 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes23)", p0));
	}

	function logBytes24(bytes24 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes24)", p0));
	}

	function logBytes25(bytes25 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes25)", p0));
	}

	function logBytes26(bytes26 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes26)", p0));
	}

	function logBytes27(bytes27 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes27)", p0));
	}

	function logBytes28(bytes28 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes28)", p0));
	}

	function logBytes29(bytes29 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes29)", p0));
	}

	function logBytes30(bytes30 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes30)", p0));
	}

	function logBytes31(bytes31 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes31)", p0));
	}

	function logBytes32(bytes32 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bytes32)", p0));
	}

	function log(uint256 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(uint256)", p0));
	}

	function log(int256 p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(int256)", p0));
	}

	function log(string memory p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string)", p0));
	}

	function log(bool p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bool)", p0));
	}

	function log(address p0) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(address)", p0));
	}

	function log(uint256 p0, uint256 p1) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,uint256)", p0, p1)
		);
	}

	function log(uint256 p0, string memory p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(uint256,string)", p0, p1));
	}

	function log(uint256 p0, bool p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(uint256,bool)", p0, p1));
	}

	function log(uint256 p0, address p1) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,address)", p0, p1)
		);
	}

	function log(string memory p0, uint256 p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string,uint256)", p0, p1));
	}

	function log(string memory p0, int256 p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string,int256)", p0, p1));
	}

	function log(string memory p0, string memory p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string,string)", p0, p1));
	}

	function log(string memory p0, bool p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string,bool)", p0, p1));
	}

	function log(string memory p0, address p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(string,address)", p0, p1));
	}

	function log(bool p0, uint256 p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bool,uint256)", p0, p1));
	}

	function log(bool p0, string memory p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bool,string)", p0, p1));
	}

	function log(bool p0, bool p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bool,bool)", p0, p1));
	}

	function log(bool p0, address p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(bool,address)", p0, p1));
	}

	function log(address p0, uint256 p1) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,uint256)", p0, p1)
		);
	}

	function log(address p0, string memory p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(address,string)", p0, p1));
	}

	function log(address p0, bool p1) internal pure {
		_sendLogPayload(abi.encodeWithSignature("log(address,bool)", p0, p1));
	}

	function log(address p0, address p1) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,address)", p0, p1)
		);
	}

	function log(uint256 p0, uint256 p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,uint256,uint256)", p0, p1, p2)
		);
	}

	function log(uint256 p0, uint256 p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,uint256,string)", p0, p1, p2)
		);
	}

	function log(uint256 p0, uint256 p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,uint256,bool)", p0, p1, p2)
		);
	}

	function log(uint256 p0, uint256 p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,uint256,address)", p0, p1, p2)
		);
	}

	function log(uint256 p0, string memory p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,string,uint256)", p0, p1, p2)
		);
	}

	function log(uint256 p0, string memory p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,string,string)", p0, p1, p2)
		);
	}

	function log(uint256 p0, string memory p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,string,bool)", p0, p1, p2)
		);
	}

	function log(uint256 p0, string memory p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,string,address)", p0, p1, p2)
		);
	}

	function log(uint256 p0, bool p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,bool,uint256)", p0, p1, p2)
		);
	}

	function log(uint256 p0, bool p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,bool,string)", p0, p1, p2)
		);
	}

	function log(uint256 p0, bool p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,bool,bool)", p0, p1, p2)
		);
	}

	function log(uint256 p0, bool p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,bool,address)", p0, p1, p2)
		);
	}

	function log(uint256 p0, address p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,address,uint256)", p0, p1, p2)
		);
	}

	function log(uint256 p0, address p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,address,string)", p0, p1, p2)
		);
	}

	function log(uint256 p0, address p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,address,bool)", p0, p1, p2)
		);
	}

	function log(uint256 p0, address p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(uint256,address,address)", p0, p1, p2)
		);
	}

	function log(string memory p0, uint256 p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,uint256,uint256)", p0, p1, p2)
		);
	}

	function log(string memory p0, uint256 p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,uint256,string)", p0, p1, p2)
		);
	}

	function log(string memory p0, uint256 p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,uint256,bool)", p0, p1, p2)
		);
	}

	function log(string memory p0, uint256 p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,uint256,address)", p0, p1, p2)
		);
	}

	function log(string memory p0, string memory p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,string,uint256)", p0, p1, p2)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		string memory p2
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,string,string)", p0, p1, p2)
		);
	}

	function log(string memory p0, string memory p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,string,bool)", p0, p1, p2)
		);
	}

	function log(string memory p0, string memory p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,string,address)", p0, p1, p2)
		);
	}

	function log(string memory p0, bool p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,bool,uint256)", p0, p1, p2)
		);
	}

	function log(string memory p0, bool p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,bool,string)", p0, p1, p2)
		);
	}

	function log(string memory p0, bool p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,bool,bool)", p0, p1, p2)
		);
	}

	function log(string memory p0, bool p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,bool,address)", p0, p1, p2)
		);
	}

	function log(string memory p0, address p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,address,uint256)", p0, p1, p2)
		);
	}

	function log(string memory p0, address p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,address,string)", p0, p1, p2)
		);
	}

	function log(string memory p0, address p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,address,bool)", p0, p1, p2)
		);
	}

	function log(string memory p0, address p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(string,address,address)", p0, p1, p2)
		);
	}

	function log(bool p0, uint256 p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,uint256,uint256)", p0, p1, p2)
		);
	}

	function log(bool p0, uint256 p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,uint256,string)", p0, p1, p2)
		);
	}

	function log(bool p0, uint256 p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,uint256,bool)", p0, p1, p2)
		);
	}

	function log(bool p0, uint256 p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,uint256,address)", p0, p1, p2)
		);
	}

	function log(bool p0, string memory p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,string,uint256)", p0, p1, p2)
		);
	}

	function log(bool p0, string memory p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,string,string)", p0, p1, p2)
		);
	}

	function log(bool p0, string memory p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,string,bool)", p0, p1, p2)
		);
	}

	function log(bool p0, string memory p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,string,address)", p0, p1, p2)
		);
	}

	function log(bool p0, bool p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,bool,uint256)", p0, p1, p2)
		);
	}

	function log(bool p0, bool p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,bool,string)", p0, p1, p2)
		);
	}

	function log(bool p0, bool p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,bool,bool)", p0, p1, p2)
		);
	}

	function log(bool p0, bool p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,bool,address)", p0, p1, p2)
		);
	}

	function log(bool p0, address p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,address,uint256)", p0, p1, p2)
		);
	}

	function log(bool p0, address p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,address,string)", p0, p1, p2)
		);
	}

	function log(bool p0, address p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,address,bool)", p0, p1, p2)
		);
	}

	function log(bool p0, address p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,address,address)", p0, p1, p2)
		);
	}

	function log(address p0, uint256 p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,uint256,uint256)", p0, p1, p2)
		);
	}

	function log(address p0, uint256 p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,uint256,string)", p0, p1, p2)
		);
	}

	function log(address p0, uint256 p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,uint256,bool)", p0, p1, p2)
		);
	}

	function log(address p0, uint256 p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,uint256,address)", p0, p1, p2)
		);
	}

	function log(address p0, string memory p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,string,uint256)", p0, p1, p2)
		);
	}

	function log(address p0, string memory p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,string,string)", p0, p1, p2)
		);
	}

	function log(address p0, string memory p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,string,bool)", p0, p1, p2)
		);
	}

	function log(address p0, string memory p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,string,address)", p0, p1, p2)
		);
	}

	function log(address p0, bool p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,bool,uint256)", p0, p1, p2)
		);
	}

	function log(address p0, bool p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,bool,string)", p0, p1, p2)
		);
	}

	function log(address p0, bool p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,bool,bool)", p0, p1, p2)
		);
	}

	function log(address p0, bool p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,bool,address)", p0, p1, p2)
		);
	}

	function log(address p0, address p1, uint256 p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,address,uint256)", p0, p1, p2)
		);
	}

	function log(address p0, address p1, string memory p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,address,string)", p0, p1, p2)
		);
	}

	function log(address p0, address p1, bool p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,address,bool)", p0, p1, p2)
		);
	}

	function log(address p0, address p1, address p2) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(address,address,address)", p0, p1, p2)
		);
	}

	function log(uint256 p0, uint256 p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		uint256 p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, uint256 p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,uint256,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		uint256 p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		bool p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, string memory p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		bool p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		address p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		string memory p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,string,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		bool p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		bool p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		bool p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, string memory p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		bool p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, bool p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		bool p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, bool p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,bool,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		uint256 p0,
		address p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(uint256 p0, address p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(uint256,address,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		uint256 p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		bool p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, uint256 p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		bool p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		address p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		uint256 p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,uint256,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		uint256 p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		bool p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		bool p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		bool p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		address p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		string memory p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,string,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, bool p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, bool p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, bool p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, bool p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, bool p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		bool p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,bool,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		uint256 p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		bool p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(string memory p0, address p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		bool p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		address p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		string memory p0,
		address p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(string,address,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		uint256 p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		uint256 p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		uint256 p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, string memory p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		uint256 p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, bool p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		uint256 p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, uint256 p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,uint256,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, string memory p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, string memory p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, string memory p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, string memory p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, string memory p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		string memory p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,string,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, uint256 p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, string memory p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		bool p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, string memory p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, string memory p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, bool p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature("log(bool,bool,bool,bool)", p0, p1, p2, p3)
		);
	}

	function log(bool p0, bool p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, address p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, bool p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,bool,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		address p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		address p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		address p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, string memory p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		address p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, bool p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		bool p0,
		address p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(bool p0, address p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(bool,address,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		uint256 p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, uint256 p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,uint256,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		uint256 p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		uint256 p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		uint256 p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		bool p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, string memory p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		bool p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		address p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		address p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		string memory p1,
		address p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,string,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		bool p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		bool p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		bool p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, string memory p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		bool p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, bool p2, string memory p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		bool p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, bool p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,bool,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, uint256 p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,uint256,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		uint256 p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,uint256,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, uint256 p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,uint256,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, uint256 p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,uint256,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		string memory p2,
		uint256 p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,string,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		string memory p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,string,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		string memory p2,
		bool p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,string,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		string memory p2,
		address p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,string,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, bool p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,bool,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		bool p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,bool,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, bool p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,bool,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, bool p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,bool,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, address p2, uint256 p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,address,uint256)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(
		address p0,
		address p1,
		address p2,
		string memory p3
	) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,address,string)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, address p2, bool p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,address,bool)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}

	function log(address p0, address p1, address p2, address p3) internal pure {
		_sendLogPayload(
			abi.encodeWithSignature(
				"log(address,address,address,address)",
				p0,
				p1,
				p2,
				p3
			)
		);
	}
}

// lib/openzeppelin-contracts/contracts/interfaces/draft-IERC1822.sol

// OpenZeppelin Contracts (last updated v5.1.0) (interfaces/draft-IERC1822.sol)

/**
 * @dev ERC-1822: Universal Upgradeable Proxy Standard (UUPS) documents a method for upgradeability through a simplified
 * proxy whose upgrades are fully controlled by the current implementation.
 */
interface IERC1822Proxiable {
	/**
	 * @dev Returns the storage slot that the proxiable contract assumes is being used to store the implementation
	 * address.
	 *
	 * IMPORTANT: A proxy pointing at a proxiable contract should not be considered proxiable itself, because this risks
	 * bricking a proxy that upgrades to it, by delegating to itself until out of gas. Thus it is critical that this
	 * function revert if invoked through a proxy.
	 */
	function proxiableUUID() external view returns (bytes32);
}

// lib/openzeppelin-contracts/contracts/utils/Address.sol

// OpenZeppelin Contracts (last updated v5.2.0) (utils/Address.sol)

/**
 * @dev Collection of functions related to the address type
 */
library Address {
	/**
	 * @dev There's no code at `target` (it is not a contract).
	 */
	error AddressEmptyCode(address target);

	/**
	 * @dev Replacement for Solidity's `transfer`: sends `amount` wei to
	 * `recipient`, forwarding all available gas and reverting on errors.
	 *
	 * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
	 * of certain opcodes, possibly making contracts go over the 2300 gas limit
	 * imposed by `transfer`, making them unable to receive funds via
	 * `transfer`. {sendValue} removes this limitation.
	 *
	 * https://consensys.net/diligence/blog/2019/09/stop-using-soliditys-transfer-now/[Learn more].
	 *
	 * IMPORTANT: because control is transferred to `recipient`, care must be
	 * taken to not create reentrancy vulnerabilities. Consider using
	 * {ReentrancyGuard} or the
	 * https://solidity.readthedocs.io/en/v0.8.20/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
	 */
	function sendValue(address payable recipient, uint256 amount) internal {
		if (address(this).balance < amount) {
			revert Errors.InsufficientBalance(address(this).balance, amount);
		}

		(bool success, bytes memory returndata) = recipient.call{value: amount}(
			""
		);
		if (!success) {
			_revert(returndata);
		}
	}

	/**
	 * @dev Performs a Solidity function call using a low level `call`. A
	 * plain `call` is an unsafe replacement for a function call: use this
	 * function instead.
	 *
	 * If `target` reverts with a revert reason or custom error, it is bubbled
	 * up by this function (like regular Solidity function calls). However, if
	 * the call reverted with no returned reason, this function reverts with a
	 * {Errors.FailedCall} error.
	 *
	 * Returns the raw returned data. To convert to the expected return value,
	 * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
	 *
	 * Requirements:
	 *
	 * - `target` must be a contract.
	 * - calling `target` with `data` must not revert.
	 */
	function functionCall(
		address target,
		bytes memory data
	) internal returns (bytes memory) {
		return functionCallWithValue(target, data, 0);
	}

	/**
	 * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
	 * but also transferring `value` wei to `target`.
	 *
	 * Requirements:
	 *
	 * - the calling contract must have an ETH balance of at least `value`.
	 * - the called Solidity function must be `payable`.
	 */
	function functionCallWithValue(
		address target,
		bytes memory data,
		uint256 value
	) internal returns (bytes memory) {
		if (address(this).balance < value) {
			revert Errors.InsufficientBalance(address(this).balance, value);
		}
		(bool success, bytes memory returndata) = target.call{value: value}(
			data
		);
		return verifyCallResultFromTarget(target, success, returndata);
	}

	/**
	 * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
	 * but performing a static call.
	 */
	function functionStaticCall(
		address target,
		bytes memory data
	) internal view returns (bytes memory) {
		(bool success, bytes memory returndata) = target.staticcall(data);
		return verifyCallResultFromTarget(target, success, returndata);
	}

	/**
	 * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
	 * but performing a delegate call.
	 */
	function functionDelegateCall(
		address target,
		bytes memory data
	) internal returns (bytes memory) {
		(bool success, bytes memory returndata) = target.delegatecall(data);
		return verifyCallResultFromTarget(target, success, returndata);
	}

	/**
	 * @dev Tool to verify that a low level call to smart-contract was successful, and reverts if the target
	 * was not a contract or bubbling up the revert reason (falling back to {Errors.FailedCall}) in case
	 * of an unsuccessful call.
	 */
	function verifyCallResultFromTarget(
		address target,
		bool success,
		bytes memory returndata
	) internal view returns (bytes memory) {
		if (!success) {
			_revert(returndata);
		} else {
			// only check if target is a contract if the call was successful and the return data is empty
			// otherwise we already know that it was a contract
			if (returndata.length == 0 && target.code.length == 0) {
				revert AddressEmptyCode(target);
			}
			return returndata;
		}
	}

	/**
	 * @dev Tool to verify that a low level call was successful, and reverts if it wasn't, either by bubbling the
	 * revert reason or with a default {Errors.FailedCall} error.
	 */
	function verifyCallResult(
		bool success,
		bytes memory returndata
	) internal pure returns (bytes memory) {
		if (!success) {
			_revert(returndata);
		} else {
			return returndata;
		}
	}

	/**
	 * @dev Reverts with returndata if present. Otherwise reverts with {Errors.FailedCall}.
	 */
	function _revert(bytes memory returndata) private pure {
		// Look for revert reason and bubble it up if present
		if (returndata.length > 0) {
			// The easiest way to bubble the revert reason is using memory via assembly
			assembly ("memory-safe") {
				let returndata_size := mload(returndata)
				revert(add(32, returndata), returndata_size)
			}
		} else {
			revert Errors.FailedCall();
		}
	}
}

// lib/openzeppelin-contracts-upgradeable/contracts/utils/ContextUpgradeable.sol

// OpenZeppelin Contracts (last updated v5.0.1) (utils/Context.sol)

/**
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract ContextUpgradeable is Initializable {
	function __Context_init() internal onlyInitializing {}

	function __Context_init_unchained() internal onlyInitializing {}
	function _msgSender() internal view virtual returns (address) {
		return msg.sender;
	}

	function _msgData() internal view virtual returns (bytes calldata) {
		return msg.data;
	}

	function _contextSuffixLength() internal view virtual returns (uint256) {
		return 0;
	}
}

// lib/openzeppelin-contracts/contracts/token/ERC1155/IERC1155.sol

// OpenZeppelin Contracts (last updated v5.3.0) (token/ERC1155/IERC1155.sol)

/**
 * @dev Required interface of an ERC-1155 compliant contract, as defined in the
 * https://eips.ethereum.org/EIPS/eip-1155[ERC].
 */
interface IERC1155 is IERC165 {
	/**
	 * @dev Emitted when `value` amount of tokens of type `id` are transferred from `from` to `to` by `operator`.
	 */
	event TransferSingle(
		address indexed operator,
		address indexed from,
		address indexed to,
		uint256 id,
		uint256 value
	);

	/**
	 * @dev Equivalent to multiple {TransferSingle} events, where `operator`, `from` and `to` are the same for all
	 * transfers.
	 */
	event TransferBatch(
		address indexed operator,
		address indexed from,
		address indexed to,
		uint256[] ids,
		uint256[] values
	);

	/**
	 * @dev Emitted when `account` grants or revokes permission to `operator` to transfer their tokens, according to
	 * `approved`.
	 */
	event ApprovalForAll(
		address indexed account,
		address indexed operator,
		bool approved
	);

	/**
	 * @dev Emitted when the URI for token type `id` changes to `value`, if it is a non-programmatic URI.
	 *
	 * If an {URI} event was emitted for `id`, the standard
	 * https://eips.ethereum.org/EIPS/eip-1155#metadata-extensions[guarantees] that `value` will equal the value
	 * returned by {IERC1155MetadataURI-uri}.
	 */
	event URI(string value, uint256 indexed id);

	/**
	 * @dev Returns the value of tokens of token type `id` owned by `account`.
	 */
	function balanceOf(
		address account,
		uint256 id
	) external view returns (uint256);

	/**
	 * @dev xref:ROOT:erc1155.adoc#batch-operations[Batched] version of {balanceOf}.
	 *
	 * Requirements:
	 *
	 * - `accounts` and `ids` must have the same length.
	 */
	function balanceOfBatch(
		address[] calldata accounts,
		uint256[] calldata ids
	) external view returns (uint256[] memory);

	/**
	 * @dev Grants or revokes permission to `operator` to transfer the caller's tokens, according to `approved`,
	 *
	 * Emits an {ApprovalForAll} event.
	 *
	 * Requirements:
	 *
	 * - `operator` cannot be the zero address.
	 */
	function setApprovalForAll(address operator, bool approved) external;

	/**
	 * @dev Returns true if `operator` is approved to transfer ``account``'s tokens.
	 *
	 * See {setApprovalForAll}.
	 */
	function isApprovedForAll(
		address account,
		address operator
	) external view returns (bool);

	/**
	 * @dev Transfers a `value` amount of tokens of type `id` from `from` to `to`.
	 *
	 * WARNING: This function can potentially allow a reentrancy attack when transferring tokens
	 * to an untrusted contract, when invoking {IERC1155Receiver-onERC1155Received} on the receiver.
	 * Ensure to follow the checks-effects-interactions pattern and consider employing
	 * reentrancy guards when interacting with untrusted contracts.
	 *
	 * Emits a {TransferSingle} event.
	 *
	 * Requirements:
	 *
	 * - `to` cannot be the zero address.
	 * - If the caller is not `from`, it must have been approved to spend ``from``'s tokens via {setApprovalForAll}.
	 * - `from` must have a balance of tokens of type `id` of at least `value` amount.
	 * - If `to` refers to a smart contract, it must implement {IERC1155Receiver-onERC1155Received} and return the
	 * acceptance magic value.
	 */
	function safeTransferFrom(
		address from,
		address to,
		uint256 id,
		uint256 value,
		bytes calldata data
	) external;

	/**
	 * @dev xref:ROOT:erc1155.adoc#batch-operations[Batched] version of {safeTransferFrom}.
	 *
	 * WARNING: This function can potentially allow a reentrancy attack when transferring tokens
	 * to an untrusted contract, when invoking {IERC1155Receiver-onERC1155BatchReceived} on the receiver.
	 * Ensure to follow the checks-effects-interactions pattern and consider employing
	 * reentrancy guards when interacting with untrusted contracts.
	 *
	 * Emits either a {TransferSingle} or a {TransferBatch} event, depending on the length of the array arguments.
	 *
	 * Requirements:
	 *
	 * - `ids` and `values` must have the same length.
	 * - If `to` refers to a smart contract, it must implement {IERC1155Receiver-onERC1155BatchReceived} and return the
	 * acceptance magic value.
	 */
	function safeBatchTransferFrom(
		address from,
		address to,
		uint256[] calldata ids,
		uint256[] calldata values,
		bytes calldata data
	) external;
}

// lib/openzeppelin-contracts/contracts/token/ERC1155/IERC1155Receiver.sol

// OpenZeppelin Contracts (last updated v5.1.0) (token/ERC1155/IERC1155Receiver.sol)

/**
 * @dev Interface that must be implemented by smart contracts in order to receive
 * ERC-1155 token transfers.
 */
interface IERC1155Receiver is IERC165 {
	/**
	 * @dev Handles the receipt of a single ERC-1155 token type. This function is
	 * called at the end of a `safeTransferFrom` after the balance has been updated.
	 *
	 * NOTE: To accept the transfer, this must return
	 * `bytes4(keccak256("onERC1155Received(address,address,uint256,uint256,bytes)"))`
	 * (i.e. 0xf23a6e61, or its own function selector).
	 *
	 * @param operator The address which initiated the transfer (i.e. msg.sender)
	 * @param from The address which previously owned the token
	 * @param id The ID of the token being transferred
	 * @param value The amount of tokens being transferred
	 * @param data Additional data with no specified format
	 * @return `bytes4(keccak256("onERC1155Received(address,address,uint256,uint256,bytes)"))` if transfer is allowed
	 */
	function onERC1155Received(
		address operator,
		address from,
		uint256 id,
		uint256 value,
		bytes calldata data
	) external returns (bytes4);

	/**
	 * @dev Handles the receipt of a multiple ERC-1155 token types. This function
	 * is called at the end of a `safeBatchTransferFrom` after the balances have
	 * been updated.
	 *
	 * NOTE: To accept the transfer(s), this must return
	 * `bytes4(keccak256("onERC1155BatchReceived(address,address,uint256[],uint256[],bytes)"))`
	 * (i.e. 0xbc197c81, or its own function selector).
	 *
	 * @param operator The address which initiated the batch transfer (i.e. msg.sender)
	 * @param from The address which previously owned the token
	 * @param ids An array containing ids of each token being transferred (order and length must match values array)
	 * @param values An array containing amounts of each token being transferred (order and length must match ids array)
	 * @param data Additional data with no specified format
	 * @return `bytes4(keccak256("onERC1155BatchReceived(address,address,uint256[],uint256[],bytes)"))` if transfer is allowed
	 */
	function onERC1155BatchReceived(
		address operator,
		address from,
		uint256[] calldata ids,
		uint256[] calldata values,
		bytes calldata data
	) external returns (bytes4);
}

// lib/openzeppelin-contracts/contracts/interfaces/IERC20.sol

// OpenZeppelin Contracts (last updated v5.0.0) (interfaces/IERC20.sol)

// src/interfaces/IFixedProductMarketMaker.sol

interface IFixedProductMarketMaker is IERC20 {
	function collateralToken() external view returns (IERC20);
	function addFunding(
		uint256 addedFunds,
		uint256[] memory distributionHint
	) external;
	function removeFunding(uint256 sharesToBurn) external;
	function removeFundingToCollateral(uint256 sharesToBurn) external;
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
	function positionIds(uint256 index) external view returns (uint256);
	function conditionIds() external view returns (bytes32[] memory);
	function conditionIds(uint256 index) external view returns (bytes32);
	function feeDenominator() external view returns (uint256);
	function fee() external view returns (uint256);
}

// lib/openzeppelin-contracts/contracts/interfaces/IERC1155.sol

// OpenZeppelin Contracts (last updated v5.0.0) (interfaces/IERC1155.sol)

// lib/openzeppelin-contracts-upgradeable/contracts/access/OwnableUpgradeable.sol

// OpenZeppelin Contracts (last updated v5.0.0) (access/Ownable.sol)

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * The initial owner is set to the address provided by the deployer. This can
 * later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract OwnableUpgradeable is Initializable, ContextUpgradeable {
	/// @custom:storage-location erc7201:openzeppelin.storage.Ownable
	struct OwnableStorage {
		address _owner;
	}

	// keccak256(abi.encode(uint256(keccak256("openzeppelin.storage.Ownable")) - 1)) & ~bytes32(uint256(0xff))
	bytes32 private constant OwnableStorageLocation =
		0x9016d09d72d40fdae2fd8ceac6b6234c7706214fd39c1cd1e609a0528c199300;

	function _getOwnableStorage()
		private
		pure
		returns (OwnableStorage storage $)
	{
		assembly {
			$.slot := OwnableStorageLocation
		}
	}

	/**
	 * @dev The caller account is not authorized to perform an operation.
	 */
	error OwnableUnauthorizedAccount(address account);

	/**
	 * @dev The owner is not a valid owner account. (eg. `address(0)`)
	 */
	error OwnableInvalidOwner(address owner);

	event OwnershipTransferred(
		address indexed previousOwner,
		address indexed newOwner
	);

	/**
	 * @dev Initializes the contract setting the address provided by the deployer as the initial owner.
	 */
	function __Ownable_init(address initialOwner) internal onlyInitializing {
		__Ownable_init_unchained(initialOwner);
	}

	function __Ownable_init_unchained(
		address initialOwner
	) internal onlyInitializing {
		if (initialOwner == address(0)) {
			revert OwnableInvalidOwner(address(0));
		}
		_transferOwnership(initialOwner);
	}

	/**
	 * @dev Throws if called by any account other than the owner.
	 */
	modifier onlyOwner() {
		_checkOwner();
		_;
	}

	/**
	 * @dev Returns the address of the current owner.
	 */
	function owner() public view virtual returns (address) {
		OwnableStorage storage $ = _getOwnableStorage();
		return $._owner;
	}

	/**
	 * @dev Throws if the sender is not the owner.
	 */
	function _checkOwner() internal view virtual {
		if (owner() != _msgSender()) {
			revert OwnableUnauthorizedAccount(_msgSender());
		}
	}

	/**
	 * @dev Leaves the contract without owner. It will not be possible to call
	 * `onlyOwner` functions. Can only be called by the current owner.
	 *
	 * NOTE: Renouncing ownership will leave the contract without an owner,
	 * thereby disabling any functionality that is only available to the owner.
	 */
	function renounceOwnership() public virtual onlyOwner {
		_transferOwnership(address(0));
	}

	/**
	 * @dev Transfers ownership of the contract to a new account (`newOwner`).
	 * Can only be called by the current owner.
	 */
	function transferOwnership(address newOwner) public virtual onlyOwner {
		if (newOwner == address(0)) {
			revert OwnableInvalidOwner(address(0));
		}
		_transferOwnership(newOwner);
	}

	/**
	 * @dev Transfers ownership of the contract to a new account (`newOwner`).
	 * Internal function without access restriction.
	 */
	function _transferOwnership(address newOwner) internal virtual {
		OwnableStorage storage $ = _getOwnableStorage();
		address oldOwner = $._owner;
		$._owner = newOwner;
		emit OwnershipTransferred(oldOwner, newOwner);
	}
}

// lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Utils.sol

// OpenZeppelin Contracts (last updated v5.2.0) (proxy/ERC1967/ERC1967Utils.sol)

/**
 * @dev This library provides getters and event emitting update functions for
 * https://eips.ethereum.org/EIPS/eip-1967[ERC-1967] slots.
 */
library ERC1967Utils {
	/**
	 * @dev Storage slot with the address of the current implementation.
	 * This is the keccak-256 hash of "eip1967.proxy.implementation" subtracted by 1.
	 */
	// solhint-disable-next-line private-vars-leading-underscore
	bytes32 internal constant IMPLEMENTATION_SLOT =
		0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

	/**
	 * @dev The `implementation` of the proxy is invalid.
	 */
	error ERC1967InvalidImplementation(address implementation);

	/**
	 * @dev The `admin` of the proxy is invalid.
	 */
	error ERC1967InvalidAdmin(address admin);

	/**
	 * @dev The `beacon` of the proxy is invalid.
	 */
	error ERC1967InvalidBeacon(address beacon);

	/**
	 * @dev An upgrade function sees `msg.value > 0` that may be lost.
	 */
	error ERC1967NonPayable();

	/**
	 * @dev Returns the current implementation address.
	 */
	function getImplementation() internal view returns (address) {
		return StorageSlot.getAddressSlot(IMPLEMENTATION_SLOT).value;
	}

	/**
	 * @dev Stores a new address in the ERC-1967 implementation slot.
	 */
	function _setImplementation(address newImplementation) private {
		if (newImplementation.code.length == 0) {
			revert ERC1967InvalidImplementation(newImplementation);
		}
		StorageSlot
			.getAddressSlot(IMPLEMENTATION_SLOT)
			.value = newImplementation;
	}

	/**
	 * @dev Performs implementation upgrade with additional setup call if data is nonempty.
	 * This function is payable only if the setup call is performed, otherwise `msg.value` is rejected
	 * to avoid stuck value in the contract.
	 *
	 * Emits an {IERC1967-Upgraded} event.
	 */
	function upgradeToAndCall(
		address newImplementation,
		bytes memory data
	) internal {
		_setImplementation(newImplementation);
		emit IERC1967.Upgraded(newImplementation);

		if (data.length > 0) {
			Address.functionDelegateCall(newImplementation, data);
		} else {
			_checkNonPayable();
		}
	}

	/**
	 * @dev Storage slot with the admin of the contract.
	 * This is the keccak-256 hash of "eip1967.proxy.admin" subtracted by 1.
	 */
	// solhint-disable-next-line private-vars-leading-underscore
	bytes32 internal constant ADMIN_SLOT =
		0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

	/**
	 * @dev Returns the current admin.
	 *
	 * TIP: To get this value clients can read directly from the storage slot shown below (specified by ERC-1967) using
	 * the https://eth.wiki/json-rpc/API#eth_getstorageat[`eth_getStorageAt`] RPC call.
	 * `0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103`
	 */
	function getAdmin() internal view returns (address) {
		return StorageSlot.getAddressSlot(ADMIN_SLOT).value;
	}

	/**
	 * @dev Stores a new address in the ERC-1967 admin slot.
	 */
	function _setAdmin(address newAdmin) private {
		if (newAdmin == address(0)) {
			revert ERC1967InvalidAdmin(address(0));
		}
		StorageSlot.getAddressSlot(ADMIN_SLOT).value = newAdmin;
	}

	/**
	 * @dev Changes the admin of the proxy.
	 *
	 * Emits an {IERC1967-AdminChanged} event.
	 */
	function changeAdmin(address newAdmin) internal {
		emit IERC1967.AdminChanged(getAdmin(), newAdmin);
		_setAdmin(newAdmin);
	}

	/**
	 * @dev The storage slot of the UpgradeableBeacon contract which defines the implementation for this proxy.
	 * This is the keccak-256 hash of "eip1967.proxy.beacon" subtracted by 1.
	 */
	// solhint-disable-next-line private-vars-leading-underscore
	bytes32 internal constant BEACON_SLOT =
		0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50;

	/**
	 * @dev Returns the current beacon.
	 */
	function getBeacon() internal view returns (address) {
		return StorageSlot.getAddressSlot(BEACON_SLOT).value;
	}

	/**
	 * @dev Stores a new beacon in the ERC-1967 beacon slot.
	 */
	function _setBeacon(address newBeacon) private {
		if (newBeacon.code.length == 0) {
			revert ERC1967InvalidBeacon(newBeacon);
		}

		StorageSlot.getAddressSlot(BEACON_SLOT).value = newBeacon;

		address beaconImplementation = IBeacon(newBeacon).implementation();
		if (beaconImplementation.code.length == 0) {
			revert ERC1967InvalidImplementation(beaconImplementation);
		}
	}

	/**
	 * @dev Change the beacon and trigger a setup call if data is nonempty.
	 * This function is payable only if the setup call is performed, otherwise `msg.value` is rejected
	 * to avoid stuck value in the contract.
	 *
	 * Emits an {IERC1967-BeaconUpgraded} event.
	 *
	 * CAUTION: Invoking this function has no effect on an instance of {BeaconProxy} since v5, since
	 * it uses an immutable beacon without looking at the value of the ERC-1967 beacon slot for
	 * efficiency.
	 */
	function upgradeBeaconToAndCall(
		address newBeacon,
		bytes memory data
	) internal {
		_setBeacon(newBeacon);
		emit IERC1967.BeaconUpgraded(newBeacon);

		if (data.length > 0) {
			Address.functionDelegateCall(
				IBeacon(newBeacon).implementation(),
				data
			);
		} else {
			_checkNonPayable();
		}
	}

	/**
	 * @dev Reverts if `msg.value` is not zero. It can be used to avoid `msg.value` stuck in the contract
	 * if an upgrade doesn't perform an initialization call.
	 */
	function _checkNonPayable() private {
		if (msg.value > 0) {
			revert ERC1967NonPayable();
		}
	}
}

// src/interfaces/IConditionalTokens.sol

interface IConditionalTokens is IERC1155 {
	function getOutcomeSlotCount(
		bytes32 conditionId
	) external view returns (uint256);

	function prepareCondition(
		address oracle,
		bytes32 questionId,
		uint outcomeSlotCount
	) external;

	function getConditionId(
		address oracle,
		bytes32 questionId,
		uint outcomeSlotCount
	) external view returns (bytes32);

	function setApprovalForAll(address operator, bool approved) external;

	function safeTransferFrom(
		address from,
		address to,
		uint256 id,
		uint256 amount,
		bytes calldata data
	) external;

	function redeemPositions(
		IERC20 collateralToken,
		bytes32 parentCollectionId,
		bytes32 conditionId,
		uint[] calldata indexSets
	) external;

	function getPositionId(
		IERC20 collateralToken,
		bytes32 collectionId
	) external pure returns (uint256);

	function getCollectionId(
		bytes32 parentCollectionId,
		bytes32 conditionId,
		uint256 indexSet
	) external view returns (bytes32);

	function payoutNumerators(
		bytes32 conditionId
	) external view returns (uint256[] memory);

	function payoutDenominator(
		bytes32 conditionId
	) external view returns (uint256);

	function reportPayouts(
		bytes32 questionId,
		uint[] calldata payouts
	) external;
}

// lib/openzeppelin-contracts-upgradeable/contracts/proxy/utils/UUPSUpgradeable.sol

// OpenZeppelin Contracts (last updated v5.3.0) (proxy/utils/UUPSUpgradeable.sol)

/**
 * @dev An upgradeability mechanism designed for UUPS proxies. The functions included here can perform an upgrade of an
 * {ERC1967Proxy}, when this contract is set as the implementation behind such a proxy.
 *
 * A security mechanism ensures that an upgrade does not turn off upgradeability accidentally, although this risk is
 * reinstated if the upgrade retains upgradeability but removes the security mechanism, e.g. by replacing
 * `UUPSUpgradeable` with a custom implementation of upgrades.
 *
 * The {_authorizeUpgrade} function must be overridden to include access restriction to the upgrade mechanism.
 */
abstract contract UUPSUpgradeable is Initializable, IERC1822Proxiable {
	/// @custom:oz-upgrades-unsafe-allow state-variable-immutable
	address private immutable __self = address(this);

	/**
	 * @dev The version of the upgrade interface of the contract. If this getter is missing, both `upgradeTo(address)`
	 * and `upgradeToAndCall(address,bytes)` are present, and `upgradeTo` must be used if no function should be called,
	 * while `upgradeToAndCall` will invoke the `receive` function if the second argument is the empty byte string.
	 * If the getter returns `"5.0.0"`, only `upgradeToAndCall(address,bytes)` is present, and the second argument must
	 * be the empty byte string if no function should be called, making it impossible to invoke the `receive` function
	 * during an upgrade.
	 */
	string public constant UPGRADE_INTERFACE_VERSION = "5.0.0";

	/**
	 * @dev The call is from an unauthorized context.
	 */
	error UUPSUnauthorizedCallContext();

	/**
	 * @dev The storage `slot` is unsupported as a UUID.
	 */
	error UUPSUnsupportedProxiableUUID(bytes32 slot);

	/**
	 * @dev Check that the execution is being performed through a delegatecall call and that the execution context is
	 * a proxy contract with an implementation (as defined in ERC-1967) pointing to self. This should only be the case
	 * for UUPS and transparent proxies that are using the current contract as their implementation. Execution of a
	 * function through ERC-1167 minimal proxies (clones) would not normally pass this test, but is not guaranteed to
	 * fail.
	 */
	modifier onlyProxy() {
		_checkProxy();
		_;
	}

	/**
	 * @dev Check that the execution is not being performed through a delegate call. This allows a function to be
	 * callable on the implementing contract but not through proxies.
	 */
	modifier notDelegated() {
		_checkNotDelegated();
		_;
	}

	function __UUPSUpgradeable_init() internal onlyInitializing {}

	function __UUPSUpgradeable_init_unchained() internal onlyInitializing {}
	/**
	 * @dev Implementation of the ERC-1822 {proxiableUUID} function. This returns the storage slot used by the
	 * implementation. It is used to validate the implementation's compatibility when performing an upgrade.
	 *
	 * IMPORTANT: A proxy pointing at a proxiable contract should not be considered proxiable itself, because this risks
	 * bricking a proxy that upgrades to it, by delegating to itself until out of gas. Thus it is critical that this
	 * function revert if invoked through a proxy. This is guaranteed by the `notDelegated` modifier.
	 */
	function proxiableUUID()
		external
		view
		virtual
		notDelegated
		returns (bytes32)
	{
		return ERC1967Utils.IMPLEMENTATION_SLOT;
	}

	/**
	 * @dev Upgrade the implementation of the proxy to `newImplementation`, and subsequently execute the function call
	 * encoded in `data`.
	 *
	 * Calls {_authorizeUpgrade}.
	 *
	 * Emits an {Upgraded} event.
	 *
	 * @custom:oz-upgrades-unsafe-allow-reachable delegatecall
	 */
	function upgradeToAndCall(
		address newImplementation,
		bytes memory data
	) public payable virtual onlyProxy {
		_authorizeUpgrade(newImplementation);
		_upgradeToAndCallUUPS(newImplementation, data);
	}

	/**
	 * @dev Reverts if the execution is not performed via delegatecall or the execution
	 * context is not of a proxy with an ERC-1967 compliant implementation pointing to self.
	 */
	function _checkProxy() internal view virtual {
		if (
			address(this) == __self || // Must be called through delegatecall
			ERC1967Utils.getImplementation() != __self // Must be called through an active proxy
		) {
			revert UUPSUnauthorizedCallContext();
		}
	}

	/**
	 * @dev Reverts if the execution is performed via delegatecall.
	 * See {notDelegated}.
	 */
	function _checkNotDelegated() internal view virtual {
		if (address(this) != __self) {
			// Must not be called through delegatecall
			revert UUPSUnauthorizedCallContext();
		}
	}

	/**
	 * @dev Function that should revert when `msg.sender` is not authorized to upgrade the contract. Called by
	 * {upgradeToAndCall}.
	 *
	 * Normally, this function will use an xref:access.adoc[access control] modifier such as {Ownable-onlyOwner}.
	 *
	 * ```solidity
	 * function _authorizeUpgrade(address) internal onlyOwner {}
	 * ```
	 */
	function _authorizeUpgrade(address newImplementation) internal virtual;

	/**
	 * @dev Performs an implementation upgrade with a security check for UUPS proxies, and additional setup call.
	 *
	 * As a security check, {proxiableUUID} is invoked in the new implementation, and the return value
	 * is expected to be the implementation slot in ERC-1967.
	 *
	 * Emits an {IERC1967-Upgraded} event.
	 */
	function _upgradeToAndCallUUPS(
		address newImplementation,
		bytes memory data
	) private {
		try IERC1822Proxiable(newImplementation).proxiableUUID() returns (
			bytes32 slot
		) {
			if (slot != ERC1967Utils.IMPLEMENTATION_SLOT) {
				revert UUPSUnsupportedProxiableUUID(slot);
			}
			ERC1967Utils.upgradeToAndCall(newImplementation, data);
		} catch {
			// The implementation is not UUPS
			revert ERC1967Utils.ERC1967InvalidImplementation(newImplementation);
		}
	}
}

// src/FPMMRouter.sol

/**
 * @title FPMMRouter
 * @dev A helper contract to simplify interaction with FixedProductMarketMaker
 */
contract FPMMRouter is
	IFPMMRouter,
	OwnableUpgradeable,
	UUPSUpgradeable,
	IERC1155Receiver
{
	IFixedProductMarketMakerFactory constant FACTORY =
		IFixedProductMarketMakerFactory(
			0xA0bEf6Bdb7E432be208dCbc1Dc80A8734F05Ba40
		);
	IConditionalTokens constant CONDITIONAL_TOKENS =
		IConditionalTokens(0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE);

	address public constant POINTS_ADDRESS =
		0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38;

	address public REWARDER;

	IRewarder public REWARDER_CONTRACT;

	mapping(uint256 => address) public markets;
	mapping(uint256 => uint256[]) public marketPositionIds; // Store position IDs for each market
	mapping(uint256 => bytes32[]) public marketConditionIds; // Store condition IDs for each market
	mapping(uint256 => Market) public marketStructs;
	uint256 public marketCount;

	address[] public whitelist;

	modifier onlyWhenActive(uint256 marketId) {
		if (isMarketClosed(marketId)) revert MarketAlreadyClosed();
		_;
	}

	modifier onlyWhenClosed(uint256 marketId) {
		if (!isMarketClosed(marketId)) revert MarketNotClosed();
		_;
	}

	modifier onlyWhitelisted() {
		bool isWhitelisted = false;
		for (uint256 i = 0; i < whitelist.length; i++) {
			if (whitelist[i] == msg.sender) {
				isWhitelisted = true;

				break;
			}
		}
		if (!isWhitelisted) revert NotInWhitelist();
		_;
	}

	constructor() {
		// Constructor implementation
	}

	function initialize(address _owner) public initializer {
		__Ownable_init(_owner);
		__UUPSUpgradeable_init();

		whitelist.push(_owner);
	}

	function initialize5() public reinitializer(5) {
		REWARDER = 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716;
		REWARDER_CONTRACT = IRewarder(REWARDER);

		// Set approvals after REWARDER is configured
		CONDITIONAL_TOKENS.setApprovalForAll(REWARDER, true);
		IERC20(POINTS_ADDRESS).approve(REWARDER, type(uint256).max);
	}

	function onERC1155Received(
		address /*operator*/,
		address /*from*/,
		uint256 /*id*/,
		uint256 /*value*/,
		bytes calldata /*data*/
	) public virtual override returns (bytes4) {
		return this.onERC1155Received.selector;
	}

	function onERC1155BatchReceived(
		address /*operator*/,
		address /*from*/,
		uint256[] calldata /*ids*/,
		uint256[] calldata /*values*/,
		bytes calldata /*data*/
	) public virtual override returns (bytes4) {
		return this.onERC1155BatchReceived.selector;
	}

	function supportsInterface(
		bytes4 interfaceId
	) public view virtual override returns (bool) {
		return
			interfaceId == type(IERC1155Receiver).interfaceId ||
			interfaceId == 0x01ffc9a7; // ERC165 interface ID
	}

	/**
	 * @dev Adds liquidity to a market
	 * @param marketId The ID of the market
	 * @param fundingAmount Amount of collateral tokens to add
	 * @param distributionHint Initial distribution hint (only needed for first funding)
	 * @param collateralToken The address of the collateral token
	 * @return sharesMinted Amount of shares minted
	 */
	function addLiquidity(
		uint256 marketId,
		uint256 fundingAmount,
		uint256[] memory distributionHint,
		address collateralToken
	) public onlyWhenActive(marketId) returns (uint256 sharesMinted) {
		if (fundingAmount == 0) revert ZeroAmount();
		if (distributionHint.length > 2) revert InvalidDistributionHintLength();

		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		uint256 balanceBefore = fpmm.balanceOf(address(this));

		IERC20(collateralToken).transferFrom(
			msg.sender,
			address(this),
			fundingAmount
		);

		fpmm.addFunding(fundingAmount, distributionHint);

		// Calculate shares minted
		uint256 balanceAfter = fpmm.balanceOf(address(this));
		sharesMinted = balanceAfter - balanceBefore;

		// Transfer LP tokens to the user
		fpmm.transfer(msg.sender, sharesMinted);

		emit LiquidityAdded(marketId, fundingAmount, sharesMinted);

		return sharesMinted;
	}

	/**
	 * @dev Removes liquidity from a market
	 * @param marketId The ID of the market
	 * @param sharesToBurn Amount of pool shares to burn
	 */
	function removeLiquidity(uint256 marketId, uint256 sharesToBurn) external {
		if (sharesToBurn == 0) revert ZeroAmount();

		address market = markets[marketId];
		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		require(
			fpmm.balanceOf(msg.sender) >= sharesToBurn,
			"Insufficient LP tokens"
		);

		fpmm.transferFrom(msg.sender, address(this), sharesToBurn);

		IERC20 collateralToken = fpmm.collateralToken();
		uint256 collateralBefore = collateralToken.balanceOf(address(this));

		fpmm.removeFundingToCollateral(sharesToBurn);

		uint256 collateralAfter = collateralToken.balanceOf(address(this));
		uint256 collateralReceived = collateralAfter - collateralBefore;

		require(
			collateralToken.transfer(msg.sender, collateralReceived),
			"Collateral transfer failed"
		);

		emit LiquidityRemoved(marketId, sharesToBurn);
	}

	/**
	 * @dev Claims winnings from a market
	 * @param marketId The ID of the market
	 * @param outcomeIndex Index of the outcome to claim
	 * @param collateralToken The address of the collateral token
	 */
	/**
	 * @dev Claims winnings from a market
	 * @param marketId The ID of the market
	 * @param outcomeIndex Index of the outcome to claim
	 * @param user The address of the user
	 */
	function claimRewards(
		uint256 marketId,
		uint256 outcomeIndex,
		address user
	) public onlyWhenClosed(marketId) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		// IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		bytes32[] memory conditionIds = marketConditionIds[marketId];
		uint256[] memory positionIds = marketPositionIds[marketId];

		if (!isMarketClosed(marketId)) revert MarketNotClosed();

		uint256[10] memory userBalance = REWARDER_CONTRACT
			.getUserMarketOutcomeTokens(user, marketId);
		if (userBalance[outcomeIndex] == 0) return;

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			userBalance[outcomeIndex]
		);

		uint256[] memory indexSets = new uint256[](1);
		indexSets[0] = 1 << outcomeIndex;

		uint256 collateralAmountBeforeRedeem = IERC20(POINTS_ADDRESS).balanceOf(
			address(this)
		);

		IERC20(POINTS_ADDRESS).approve(REWARDER, type(uint256).max);

		CONDITIONAL_TOKENS.redeemPositions(
			IERC20(POINTS_ADDRESS),
			bytes32(0),
			conditionIds[0],
			indexSets
		);

		uint256 collateralAmountAfterRedeem = IERC20(POINTS_ADDRESS).balanceOf(
			address(this)
		);

		uint256 collateralAmount = collateralAmountAfterRedeem -
			collateralAmountBeforeRedeem;

		REWARDER_CONTRACT.increaseBalancesOnSell(
			user,
			collateralAmount,
			userBalance[outcomeIndex],
			marketId,
			outcomeIndex
		);

		emit RewardsClaimed(user, marketId, outcomeIndex, collateralAmount);
	}

	/**
	 * @dev Buys outcome tokens from a market
	 * @param marketId The ID of the market
	 * @param investmentAmount Amount of collateral to invest
	 * @param outcomeIndex Index of the outcome to buy
	 * @param minOutcomeTokensToBuy Minimum acceptable amount of outcome tokens
	 * @param buyer The address of the buyer
	 * @return outcomeTokensBought Amount of outcome tokens bought
	 */
	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	)
		external
		virtual
		onlyWhenActive(marketId)
		returns (uint256 outcomeTokensBought)
	{
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (investmentAmount == 0) revert ZeroAmount();
		if (isMarketClosed(marketId)) revert MarketAlreadyClosed();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		outcomeTokensBought = fpmm.calcBuyAmount(
			investmentAmount,
			outcomeIndex
		);
		if (outcomeTokensBought < minOutcomeTokensToBuy)
			revert SlippageTooHigh();

		IERC20 collateralToken = fpmm.collateralToken();

		collateralToken.approve(address(REWARDER_CONTRACT), investmentAmount);

		REWARDER_CONTRACT.decreaseBalancesOnBuy(
			buyer,
			address(this),
			investmentAmount,
			outcomeTokensBought,
			marketId,
			outcomeIndex
		);

		collateralToken.approve(market, investmentAmount);

		fpmm.buy(investmentAmount, outcomeIndex, minOutcomeTokensToBuy);

		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		CONDITIONAL_TOKENS.safeTransferFrom(
			address(this),
			REWARDER,
			positionIds[outcomeIndex],
			outcomeTokensBought,
			""
		);

		marketStructs[marketId].users.push(buyer);

		emit TokensBought(
			marketId,
			outcomeIndex,
			investmentAmount,
			outcomeTokensBought
		);

		return outcomeTokensBought;
	}

	/**
	 * @dev Sells outcome tokens to a market
	 * @param marketId The ID of the market
	 * @param outcomeTokensToSell Amount of outcome tokens to sell
	 * @param outcomeIndex Index of the outcome to sell
	 * @param minReturnAmount Minimum amount of collateral to receive back
	 * @param seller The address of the seller
	 * @return outcomeTokensSold Amount of outcome tokens sold
	 */
	function sellOutcomeTokens(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller
	)
		external
		virtual
		onlyWhenActive(marketId)
		onlyWhitelisted
		returns (uint256 outcomeTokensSold)
	{
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (outcomeTokensToSell == 0) revert ZeroAmount();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		uint256 returnAmount = calcReturnAmountForTokens(
			marketId,
			outcomeTokensToSell,
			outcomeIndex
		);

		if (returnAmount < minReturnAmount) revert SlippageTooHigh();

		uint256[] memory positionIds = marketPositionIds[marketId];
		if (positionIds.length <= outcomeIndex) revert InvalidOutcomeIndex();

		uint256 routerBalanceBefore = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		REWARDER_CONTRACT.transferOutcomeTokens(
			positionIds[outcomeIndex],
			outcomeTokensToSell
		);

		uint256 routerBalanceAfter = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		fpmm.sell(returnAmount, outcomeIndex, outcomeTokensToSell);

		// Calculate actual tokens sold
		uint256 routerBalanceFinal = CONDITIONAL_TOKENS.balanceOf(
			address(this),
			positionIds[outcomeIndex]
		);

		// Ensure we don't have underflow
		if (routerBalanceAfter >= routerBalanceFinal) {
			outcomeTokensSold = routerBalanceAfter - routerBalanceFinal;
		} else {
			outcomeTokensSold = 0;
		}

		if (routerBalanceFinal > routerBalanceBefore) {
			uint256 excessTokens = routerBalanceFinal - routerBalanceBefore;
			CONDITIONAL_TOKENS.safeTransferFrom(
				address(this),
				address(REWARDER_CONTRACT),
				positionIds[outcomeIndex],
				excessTokens,
				""
			);
		}

		REWARDER_CONTRACT.increaseBalancesOnSell(
			seller,
			returnAmount,
			outcomeTokensSold,
			marketId,
			outcomeIndex
		);

		emit TokensSold(
			marketId,
			outcomeIndex,
			outcomeTokensSold,
			returnAmount
		);

		return outcomeTokensSold;
	}

	function addToWhitelist(address adminAddress) external onlyOwner {
		whitelist.push(adminAddress);
	}

	function removeFromWhitelist(address user) external onlyOwner {
		if (user == address(0)) revert ZeroAddress();

		for (uint256 i = 0; i < whitelist.length; i++) {
			if (whitelist[i] == user) {
				whitelist[i] = whitelist[whitelist.length - 1];

				whitelist.pop();

				return;
			}
		}
		revert AddressToRemoveNotFound();
	}

	/**
	 * @dev Creates a new prediction market
	 * @param collateralToken The address of the collateral token
	 * @param collateralAmount The amount of collateral to be added to the market
	 * @param fee The fee (in 10^18 format, where 1 = 100%)
	 * @param questionId The question ID
	 * @param outcomeSlotCount The number of outcome slots
	 * @return marketId The ID of the created market
	 */
	function createMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32 questionId,
		uint256 outcomeSlotCount
	) external onlyWhitelisted returns (uint256 marketId) {
		if (questionId == 0) revert InvalidQuestionId();
		if (outcomeSlotCount <= 1) revert InvalidOutcomeSlotCount();

		// Prepare condition first
		CONDITIONAL_TOKENS.prepareCondition(
			address(this),
			questionId,
			outcomeSlotCount
		);

		// Get condition ID
		bytes32 conditionId = CONDITIONAL_TOKENS.getConditionId(
			address(this),
			questionId,
			outcomeSlotCount
		);

		bytes32[] memory conditionIds = new bytes32[](1);
		conditionIds[0] = conditionId;

		// Create the market through factory
		address marketAddress = FACTORY.createFixedProductMarketMaker(
			address(CONDITIONAL_TOKENS),
			collateralToken,
			conditionIds,
			fee
		);

		// Assign market ID and store market address
		marketId = marketCount;
		markets[marketId] = marketAddress;

		// Calculate position IDs after market creation
		uint256[] memory positionIds = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			bytes32 collectionId = CONDITIONAL_TOKENS.getCollectionId(
				bytes32(0), // parent collection (empty for root)
				conditionId,
				1 << i // Binary representation of outcome
			);

			positionIds[i] = CONDITIONAL_TOKENS.getPositionId(
				IERC20(collateralToken),
				collectionId
			);
		}

		// Store position IDs and condition IDs
		marketPositionIds[marketId] = positionIds;
		marketConditionIds[marketId] = conditionIds;

		// Create market struct
		marketStructs[marketId] = Market(
			marketAddress,
			marketId,
			positionIds,
			conditionIds,
			new address[](0),
			false,
			false
		);

		// Increment market count
		marketCount++;

		// Set approvals for the market
		IERC20(collateralToken).approve(marketAddress, type(uint256).max);
		CONDITIONAL_TOKENS.setApprovalForAll(marketAddress, true);

		// Add initial liquidity if specified
		if (collateralAmount > 0) {
			uint256[] memory distributionHint = new uint256[](outcomeSlotCount);
			uint256 equalShare = 100 / outcomeSlotCount;
			for (uint256 i = 0; i < outcomeSlotCount; i++) {
				distributionHint[i] = equalShare;
			}

			addLiquidity(
				marketId,
				collateralAmount,
				distributionHint,
				collateralToken
			);
		}

		emit MarketCreated(marketId, marketAddress, conditionIds);
	}

	function closeMarket(
		bytes32 questionId,
		uint256 outcomeIndex,
		uint256 marketId
	) external onlyWhitelisted {
		if (isMarketClosed(marketId)) revert MarketAlreadyClosed();

		bytes32[] memory conditionIds = marketConditionIds[marketId];

		uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
			conditionIds[0]
		);

		uint256[] memory payouts = new uint256[](outcomeSlotCount);
		for (uint256 i = 0; i < outcomeSlotCount; i++) {
			payouts[i] = 0;
		}
		payouts[outcomeIndex] = 1;

		CONDITIONAL_TOKENS.reportPayouts(questionId, payouts);

		marketStructs[marketId].isClosed = true;

		for (uint256 i = 0; i < marketStructs[marketId].users.length; i++) {
			address user = marketStructs[marketId].users[i];
			claimRewards(marketId, outcomeIndex, user);
		}

		emit MarketClosed(marketId, block.timestamp);
	}

	function setRewarder(address newRewarder) external onlyOwner {
		REWARDER = newRewarder;
		REWARDER_CONTRACT = IRewarder(newRewarder);

		// Set approvals after REWARDER is configured
		CONDITIONAL_TOKENS.setApprovalForAll(newRewarder, true);
		IERC20(POINTS_ADDRESS).approve(newRewarder, type(uint256).max);
		REWARDER_CONTRACT.setRouterAddress(REWARDER);
	}

	/**
	 * @dev Withdraws accumulated fees from a market
	 * @param marketId The ID of the market
	 * @return feeAmount Amount of fees withdrawn
	 */
	function withdrawMarketFees(
		uint256 marketId
	) external onlyOwner returns (uint256 feeAmount) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);

		// Check withdrawable fees
		feeAmount = fpmm.feesWithdrawableBy(address(this));

		// Withdraw fees
		if (feeAmount > 0) {
			fpmm.withdrawFees(address(this));
		}

		return feeAmount;
	}

	function getOutcomePrices(
		uint256 marketId
	) public view returns (uint256[] memory) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		uint256[] memory poolBalances = fpmm.getPoolBalances();
		uint256[] memory prices = new uint256[](poolBalances.length);

		uint totalLiquidity = 0;
		for (uint i = 0; i < poolBalances.length; i++) {
			totalLiquidity = totalLiquidity + poolBalances[i];
		}

		for (uint i = 0; i < poolBalances.length; i++) {
			prices[i] =
				((totalLiquidity - poolBalances[i]) * 1e18) /
				totalLiquidity;
		}

		return prices;
	}

	function getOutcomePrices(
		uint256[] memory marketIds
	) public view returns (MarketPrices[] memory marketPrices) {
		if (marketIds.length == 0) revert ZeroAmount();
		for (uint256 i = 0; i < marketIds.length; i++) {
			uint256 marketId = marketIds[i];

			uint256[] memory prices = getOutcomePrices(marketId);

			marketPrices[i] = MarketPrices(marketId, prices);
		}
	}

	function getPositionIds(
		uint256 marketId
	) public view returns (uint256[] memory positionIds) {
		positionIds = marketPositionIds[marketId];
	}

	/**
	 * @dev Gets market information
	 * @param marketId The ID of the market
	 * @return marketAddress The address of the market
	 */
	function getMarketAddress(
		uint256 marketId
	) external view returns (address marketAddress) {
		marketAddress = markets[marketId];
		if (marketAddress == address(0)) revert ZeroAddress();

		return marketAddress;
	}

	/**
	 * @dev Checks if a market is closed
	 * @param marketId The ID of the market
	 * @return isMarketClosed True if the market is closed, false otherwise
	 */
	function isMarketClosed(uint256 marketId) public view returns (bool) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		bytes32[] memory conditionIds = marketConditionIds[marketId];

		bool isClosed = true;

		for (uint256 i = 0; i < conditionIds.length; i++) {
			uint256 outcomeSlotCount = CONDITIONAL_TOKENS.getOutcomeSlotCount(
				conditionIds[i]
			);
			if (outcomeSlotCount == 0) {
				isClosed = false;
				break;
			}

			try CONDITIONAL_TOKENS.payoutDenominator(conditionIds[i]) returns (
				uint256 denominator
			) {
				if (denominator == 0) {
					isClosed = false;
					break;
				}
			} catch {
				isClosed = false;
				break;
			}
		}

		return isClosed;
	}

	function calculateSharesBuyAmount(
		uint256 marketId,
		uint256 outcomeIndex,
		uint256 amount
	) external view returns (uint256 returnAmount) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		return fpmm.calcBuyAmount(amount, outcomeIndex);
	}

	function calcReturnAmountForTokens(
		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex
	) public view returns (uint256 returnAmount) {
		address market = markets[marketId];
		if (market == address(0)) revert MarketDoesNotExist();
		if (outcomeIndex >= marketPositionIds[marketId].length)
			revert InvalidOutcomeIndex();

		IFixedProductMarketMaker fpmm = IFixedProductMarketMaker(market);
		uint256[] memory poolBalances = fpmm.getPoolBalances();
		uint256 fee = fpmm.fee();

		uint256 newOutcomeBalance = poolBalances[outcomeIndex] +
			outcomeTokensToSell;
		uint256 SCALE = 1e18;

		uint256 currentInvariant = SCALE;
		for (uint256 i = 0; i < poolBalances.length; i++) {
			currentInvariant = (currentInvariant * poolBalances[i]) / SCALE;
		}

		uint256 totalReduction = 0;

		for (uint256 i = 0; i < poolBalances.length; i++) {
			if (i != outcomeIndex) {
				uint256 newBalance = currentInvariant;
				for (uint256 j = 0; j < poolBalances.length; j++) {
					if (j != i) {
						if (j == outcomeIndex) {
							newBalance =
								(newBalance * SCALE) /
								newOutcomeBalance;
						} else {
							newBalance = (newBalance * SCALE) / poolBalances[j];
						}
					}
				}

				if (poolBalances[i] > newBalance) {
					totalReduction += poolBalances[i] - newBalance;
				}
			}
		}

		returnAmount = (totalReduction * (SCALE - fee)) / SCALE;

		return returnAmount;
	}

	function _authorizeUpgrade(
		address newImplementation
	) internal override onlyOwner {}
}
