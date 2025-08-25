// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {FPMMRouter} from "../../src/FPMMRouter.sol";
import {IFPMMRouter} from "../../src/interfaces/IFPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract RemoveFromWhitelistTest is Test {
	FPMMRouter fpmmRouter;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address factory = DevConfig.FACTORY;
	address conditionalTokens = DevConfig.CONDITIONAL_TOKENS;
	address randomAddress = DevConfig.RANDOM_USER;

	uint256 returnAmount = 10000000;
	uint256 outcomeIndex = 1;
	uint256 maxOutcomeTokensToSell = 100000000;

	function setUp() public {
		vm.createSelectFork(DevConfig.RPC_URL);

		vm.startPrank(owner);

		FPMMRouter impl = new FPMMRouter();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));

		vm.stopPrank();
	}

	function test_removeFromWhiteListSuccess() public {
		vm.prank(owner);
		fpmmRouter.addToWhitelist(randomAddress);

		vm.assumeNoRevert();
		_createMarket("blablabla blelble");

		vm.prank(owner);
		fpmmRouter.removeFromWhitelist(randomAddress);

		vm.expectRevert(IFPMMRouter.NotInWhitelist.selector);
		_createMarket("new question");
	}

	function test_RevertIf_receiverZeroAddress() public {
		address invalidUser = address(0);

		vm.startPrank(owner);
		vm.expectRevert(IFPMMRouter.ZeroAddress.selector);
		fpmmRouter.removeFromWhitelist(invalidUser);

		vm.stopPrank();
	}

	function _createMarket(
		string memory question
	) public returns (uint256 marketId) {
		uint256 fee = 500;

		bytes32 questionId = keccak256(
			abi.encodePacked(address(owner), question)
		);
		uint256 outComeSlots = 2;

		vm.prank(randomAddress);
		marketId = fpmmRouter.createMarket(
			collateralToken,
			0,
			fee,
			questionId,
			outComeSlots
		);
	}
}
