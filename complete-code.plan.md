<!-- 69d85a5f-2372-43a0-ac71-22538dc5d772 b0f0f0a4-2133-4def-9c24-a9d3843ab400 -->
# Complete Source Code Audit

## Critical Issues Found

### 1. **RewardsManagerLib.sol - Incomplete Implementation**

- Line 71-78: `checkUsersMarketRewards` returns hardcoded values `(true, 0)` with TODO comment
- This is a placeholder that doesn't check actual user rewards

### 2. **TradingManagerLib.sol - Redundant Approval**

- Lines 123, 135: Double approval of collateralToken - first to vault, then to FPMM
- Gas waste: approval to vault at line 123 is unnecessary since tokens are transferred from vault to router

### 3. **TradingManagerLib.sol - Missing Return Statement**

- Line 145: `_executeBuy` doesn't return `sharesBought` but function signature expects it
- This will cause compilation issues or undefined behavior

### 4. **TradingManagerLib.sol - Missing Return Statement**

- Line 202: `_executeSell` doesn't return `sharesSold` but function signature expects it

### 5. **RewardsManagerLib.sol - Redundant Approval**

- Line 48: Approves vault for max uint256 every time `claimMarketRewards` is called
- Should approve once or check existing allowance first

### 6. **MarketManagerLib.sol - Commented Code**

- Line 114: Commented approval line that may indicate incomplete refactoring
- Should be removed or properly implemented

### 7. **LiquidityManagerLib.sol - Missing SafeERC20**

- Line 37: Uses `transferFrom` without SafeERC20 wrapper
- Inconsistent with Vault.sol which uses SafeERC20

### 8. **LiquidityManagerLib.sol - Missing Return Value Check**

- Line 44: `fpmm.transfer` return value not checked
- Could silently fail

### 9. **LiquidityManagerLib.sol - Missing Return Value Check**

- Line 67: `fpmm.transferFrom` return value not checked

### 10. **Vault.sol - Unbounded Loop Risk**

- Lines 212-219: `emergencyWithdraw` loops through all token addresses
- If tokenAddresses array grows large, could hit gas limit

### 11. **Vault.sol - Unbounded Loop Risk**

- Lines 286-294: `removeTokenFromList` loops through all tokens
- Linear search is gas-inefficient for large arrays

### 12. **Vault.sol - Unbounded Loop Risk**

- Lines 342-347: `_isTokenExists` loops through all tokens

### 13. **UtilsLib.sol - Hardcoded Iteration Limit**

- Lines 57, 112: Binary search uses hardcoded 50 iterations
- May not converge for extreme values

### 14. **UtilsLib.sol - Division Before Multiplication**

- Line 31: `((totalLiquidity - poolBalances[i]) * 1e18) / totalLiquidity`
- Could lose precision, though order is correct here

### 15. **AddressesProvider.sol - Missing Zero Address Validation**

- Lines 36-42: Initialize function doesn't validate addresses
- Should use `notZeroAddress` modifier for all address parameters

### 16. **IFPMMRouterV2.sol - Duplicate Function Declaration**

- Lines 72, 78: `getOutcomePrices` declared twice

### 17. **Base.sol - Inconsistent Initialization**

- Lines 85-90: `initialize` function initializes all modules but FPMMRouterV2 calls it then adds more initialization
- Could lead to double initialization vulnerabilities

### 18. **MarketManagerLib.sol - Unlimited Approval**

- Line 196: Approves collateral token for max uint256 to market address
- Line 197: Approves conditional tokens for all to market address
- Security risk if market contract is compromised

### 19. **UtilsLib.sol - Potential Division by Zero**

- Line 84: `if (totalSupply == 0) return 0;` handles it
- But line 88 could still divide by zero if poolBalances is manipulated

### 20. **LiquidityManagerLib.sol - Integer Division Precision Loss**

- Line 83: `uint256 equalShare = 10000 / outcomeSlotCount;`
- For outcomeSlotCount=3, equalShare=3333, sum=9999 not 10000
- Distribution hint won't sum to 10000

## Gas Optimization Issues

### 21. **Vault.sol - Storage Read in Loop**

- Lines 212-219: Reads `vs.tokenAddresses[i]` in loop
- Cache array length and use memory variable

### 22. **Vault.sol - Multiple Storage Reads**

- Lines 68-71: Reads storage multiple times
- Cache `vs.usersData[msg.sender]` once

### 23. **UtilsLib.sol - Redundant Storage Reads**

- Multiple functions call `MarketsStorage.getMarketsStorage()` and read same data
- Could be optimized with caching

### 24. **Base.sol - Redundant Parentheses**

- Lines 59, 64, 69, 74-76: Unnecessary parentheses in require statements
- Wastes gas on parsing

### 25. **TradingManagerLib.sol - Redundant Balance Checks**

- Lines 163-171, 174-177: Multiple balance checks when one would suffice

## Code Quality Issues

### 26. **Inconsistent Error Handling**

- Some functions use `require` with custom errors, others use `revert`
- Should standardize on one approach

### 27. **Missing NatSpec Documentation**

- Most functions lack proper NatSpec comments
- Makes code harder to audit and maintain

### 28. **Inconsistent Naming**

- `wAvax` vs `WAVAX` inconsistent capitalization
- `getwAvaxAddress` should be `getWAvaxAddress`

### 29. **Magic Numbers**

- Line 83 LiquidityManagerLib: `10000` magic number
- Line 31 UtilsLib: `1e18` magic number
- Should use constants

### 30. **Unused Imports**

- Multiple files import interfaces that aren't used in the file

## Logic Issues

### 31. **Market Closure Without Validation**

- `closeMarket` doesn't validate if outcomeIndex is within valid range
- Could report invalid payout

### 32. **No Validation of Distribution Hint Sum**

- `addLiquidity` checks length but not if distribution sums to 10000
- Could cause unexpected liquidity distribution

### 33. **Missing Event Emission**

- `removeTokenFromList` doesn't emit event on successful removal
- Inconsistent with `addNewToken`

### 34. **Vault Receive Function Security**

- Lines 351-364: Automatically wraps ETH to WAVAX
- No way to prevent accidental ETH sends

### 35. **RewardsManagerLib Early Return**

- Line 34: Returns silently if balance is 0
- Should emit event or revert with clear message

## Recommendations Summary

1. Complete `checkUsersMarketRewards` implementation
2. Remove redundant approvals and optimize approval patterns
3. Add missing return statements in trading functions
4. Implement SafeERC20 consistently across all contracts
5. Add bounds checking for all loops
6. Validate all input parameters including addresses in initialize
7. Remove duplicate interface declarations
8. Fix distribution hint calculation for edge cases
9. Add comprehensive NatSpec documentation
10. Standardize error handling approach
11. Add validation for market closure outcome index
12. Implement event emission for all state changes
13. Use constants for magic numbers
14. Optimize storage reads with caching
15. Consider using EnumerableSet for token management