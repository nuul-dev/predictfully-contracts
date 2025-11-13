// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IAddressesProviderEvents} from "src/interfaces/misc/IAddressesProviderEvents.sol";
interface IAddressesProvider is IAddressesProviderEvents {
	function setWhitelist(address _whitelist) external;
	function setVault(address _vault) external;
	function setRouter(address _fpmmRouter) external;
	function setRewarder(address _rewarder) external;
	function setConditionalTokens(address _conditionalTokens) external;
	function setFactory(address _factory) external;
	function setPointsAddress(address _pointsAddress) external;
	function setwAvaxAddress(address _wAvaxAddress) external;

	function getWhitelist() external view returns (address);
	function getVault() external view returns (address);
	function getRouter() external view returns (address);
	function getRewarder() external view returns (address);
	function getConditionalTokens() external view returns (address);
	function getFactory() external view returns (address);
	function getPointsAddress() external view returns (address);
	function getwAvaxAddress() external view returns (address);
}
