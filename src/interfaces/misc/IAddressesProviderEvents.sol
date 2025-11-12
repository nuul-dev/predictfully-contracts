// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IAddressesProviderEvents {
	event WhitelistSet(address oldWhitelist, address newWhitelist);
	event VaultSet(address oldVault, address newVault);
	event FpmmRouterSet(address oldFpmmRouter, address newFpmmRouter);
	event RewarderSet(address oldRewarder, address newRewarder);
	event ConditionalTokensSet(address oldConditionalTokens, address newConditionalTokens);
	event FactorySet(address oldFactory, address newFactory);
	event PointsAddressSet(address oldPointsAddress, address newPointsAddress);
	event wAvaxAddressSet(address oldwAvax, address newwAvax);
}
