// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import "../../src/FPMMRouter.sol";
import "../../src/interfaces/IFPMMRouter.sol";
import {DevConfig} from "../../test/devConfig.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract ClaimDailyRewardsTest is Test {
	FPMMRouter fpmmRouter;
	address owner = DevConfig.OWNER;
	address collateralToken = DevConfig.COLLATERAL_TOKEN;
	address randomUser = DevConfig.RANDOM_USER;

	uint256 rewardAmount = 1000000000000000000; // 1 token

	function setUp() public {
		vm.createSelectFork(vm.envString("DEPLOY_RPC_URL"));

		vm.prank(owner);

		FPMMRouter impl = new FPMMRouter();
		bytes memory data = abi.encodeWithSignature(
			"initialize(address)",
			owner
		);
		ERC1967Proxy proxy = new ERC1967Proxy(address(impl), data);
		fpmmRouter = FPMMRouter(address(proxy));
	}

	function test_claimDailyRewards() public {
		// Fund user with collateral tokens
		deal(collateralToken, randomUser, rewardAmount);

		uint256 userBalanceBefore = IERC20(collateralToken).balanceOf(
			randomUser
		);
		uint256 routerBalanceBefore = IERC20(collateralToken).balanceOf(
			address(fpmmRouter)
		);

		vm.startPrank(randomUser);
		// Approve tokens for router
		IERC20(collateralToken).approve(address(fpmmRouter), rewardAmount);

		// Expect event emission
		// vm.expectEmit(true, true, false, true);
		// emit DailyRewardsClaimed(randomUser, collateralToken, rewardAmount);

		fpmmRouter.claimDailyRewards(randomUser, collateralToken, rewardAmount);
		vm.stopPrank();

		// Verify tokens were transferred
		uint256 userBalanceAfter = IERC20(collateralToken).balanceOf(
			randomUser
		);
		uint256 routerBalanceAfter = IERC20(collateralToken).balanceOf(
			address(fpmmRouter)
		);

		assertEq(
			userBalanceAfter,
			userBalanceBefore - rewardAmount,
			"User balance should be decreased"
		);
		assertEq(
			routerBalanceAfter,
			routerBalanceBefore + rewardAmount,
			"Router balance should be increased"
		);
	}

	function test_revertIf_ZeroAmount() public {
		uint256 zeroAmount = 0;

		vm.expectRevert(); // transferFrom will revert on zero amount
		fpmmRouter.claimDailyRewards(randomUser, collateralToken, zeroAmount);
	}

	function test_revertIf_InsufficientAllowance() public {
		// Fund user but don't approve
		deal(collateralToken, randomUser, rewardAmount);

		vm.prank(randomUser);
		vm.expectRevert(); // transferFrom will revert on insufficient allowance
		fpmmRouter.claimDailyRewards(randomUser, collateralToken, rewardAmount);
	}

	function test_revertIf_InsufficientBalance() public {
		// Don't fund user but approve
		vm.startPrank(randomUser);
		IERC20(collateralToken).approve(address(fpmmRouter), rewardAmount);

		vm.expectRevert(); // transferFrom will revert on insufficient balance
		fpmmRouter.claimDailyRewards(randomUser, collateralToken, rewardAmount);
		vm.stopPrank();
	}

	function test_revertIf_ZeroAddress() public {
		address zeroAddress = address(0);

		vm.expectRevert(); // transferFrom will revert on zero address
		fpmmRouter.claimDailyRewards(
			zeroAddress,
			collateralToken,
			rewardAmount
		);
	}
}
