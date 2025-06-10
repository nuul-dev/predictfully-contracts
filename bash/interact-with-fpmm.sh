#!/bin/bash
set -e

# Configuration variables
HELPER_ADDRESS="0xa513E6E4b8f2a923D98304ec87F64353C4D5C853"
COLLATERAL_TOKEN="0x5FbDB2315678afecb367f032d93F642f64180aa3"
OWNER_PRIVATE_KEY="0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
RPC_URL="http://localhost:8545"
GAS_PRICE="1500000000"
CHAIN_ID="1337"

# Check if all required environment variables are set
if [ -z "$HELPER_ADDRESS" ]; then
  echo "Please set HELPER_ADDRESS"
  exit 1
fi

if [ -z "$COLLATERAL_TOKEN" ]; then
  echo "Please set COLLATERAL_TOKEN to the token address that will be used as collateral"
  exit 1
fi

if [ -z "$OWNER_PRIVATE_KEY" ]; then
  echo "Please set OWNER_PRIVATE_KEY"
  exit 1
fi

if [ -z "$RPC_URL" ]; then
  echo "Please set RPC_URL"
  exit 1
fi

# 1. Create a new market
create_market() {
  echo "Creating a new market..."
  
  # Example condition IDs - these should be the real condition IDs from your system
  # In a real scenario, you might need to create conditions first on the ConditionalTokens contract
  CONDITION_IDS='["0x1234567890123456789012345678901234567890123456789012345678901234"]'
  
  # Fee is 2% (0.02 * 10^18)
  FEE="20000000000000000"
  
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$HELPER_ADDRESS" \
    "createMarket(address,bytes32[],uint256)" \
    "$COLLATERAL_TOKEN" \
    "$CONDITION_IDS" \
    "$FEE"
    
  echo "Market created! Getting market count..."
  
  # Get the ID of the created market (marketCount - 1)
  MARKET_COUNT=$(cast call \
    --rpc-url "$RPC_URL" \
    "$HELPER_ADDRESS" \
    "marketCount()(uint256)")
    
  MARKET_ID=$((MARKET_COUNT - 1))
  echo "New market ID: $MARKET_ID"
  
  # Return the market ID for use in subsequent functions
  echo "$MARKET_ID"
}

# 2. Add liquidity to a market
add_liquidity() {
  MARKET_ID=$1
  FUNDING_AMOUNT="1000000000000000000" # 1 token with 18 decimals
  DISTRIBUTION_HINT='[1, 1]' # Equal distribution for binary outcome
  
  echo "Adding liquidity to market $MARKET_ID..."
  
  # First, approve the fpmmHelper to spend our collateral tokens
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$COLLATERAL_TOKEN" \
    "approve(address,uint256)" \
    "$HELPER_ADDRESS" \
    "$FUNDING_AMOUNT"
    
  echo "Approved token transfer. Now adding liquidity..."
  
  # Add liquidity
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$HELPER_ADDRESS" \
    "addLiquidity(uint256,uint256,uint256[])" \
    "$MARKET_ID" \
    "$FUNDING_AMOUNT" \
    "$DISTRIBUTION_HINT"
    
  echo "Liquidity added to market $MARKET_ID"
}

# 3. Buy outcome tokens
buy_outcome_tokens() {
  MARKET_ID=$1
  INVESTMENT_AMOUNT="100000000000000000" # 0.1 token with 18 decimals
  OUTCOME_INDEX=0 # Buy the first outcome (index 0)
  MIN_OUTCOME_TOKENS="1" # Minimum tokens to buy to protect against slippage
  
  echo "Buying outcome tokens from market $MARKET_ID..."
  
  # First, approve the fpmmHelper to spend our collateral tokens
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$COLLATERAL_TOKEN" \
    "approve(address,uint256)" \
    "$HELPER_ADDRESS" \
    "$INVESTMENT_AMOUNT"
    
  echo "Approved token transfer. Now buying tokens..."
  
  # Buy tokens
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$HELPER_ADDRESS" \
    "buyOutcomeTokens(uint256,uint256,uint256,uint256)" \
    "$MARKET_ID" \
    "$INVESTMENT_AMOUNT" \
    "$OUTCOME_INDEX" \
    "$MIN_OUTCOME_TOKENS"
    
  echo "Bought outcome tokens for market $MARKET_ID"
}

# 4. Sell outcome tokens
sell_outcome_tokens() {
  MARKET_ID=$1
  RETURN_AMOUNT="50000000000000000" # 0.05 token with 18 decimals
  OUTCOME_INDEX=0 # Sell the first outcome (index 0)
  MAX_OUTCOME_TOKENS_TO_SELL="1000000000000000000000" # Maximum tokens to sell (high limit)
  
  echo "Selling outcome tokens to market $MARKET_ID..."
  
  # Sell tokens
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$HELPER_ADDRESS" \
    "sellOutcomeTokens(uint256,uint256,uint256,uint256)" \
    "$MARKET_ID" \
    "$RETURN_AMOUNT" \
    "$OUTCOME_INDEX" \
    "$MAX_OUTCOME_TOKENS_TO_SELL"
    
  echo "Sold outcome tokens for market $MARKET_ID"
}

# 5. Remove liquidity
remove_liquidity() {
  MARKET_ID=$1
  
  echo "Getting market info to determine shares to burn..."
  
  # Get the market address
  MARKET_ADDRESS=$(cast call \
    --rpc-url "$RPC_URL" \
    "$HELPER_ADDRESS" \
    "markets(uint256)(address)" \
    "$MARKET_ID")
    
  # Get shares balance of the helper contract
  SHARES_BALANCE=$(cast call \
    --rpc-url "$RPC_URL" \
    "$MARKET_ADDRESS" \
    "balanceOf(address)(uint256)" \
    "$HELPER_ADDRESS")
    
  echo "Shares balance: $SHARES_BALANCE"
  
  # If the balance is greater than 0, remove liquidity
  if [ "$SHARES_BALANCE" -gt "0" ]; then
    echo "Removing liquidity from market $MARKET_ID..."
    
    cast send \
      --private-key "$OWNER_PRIVATE_KEY" \
      --rpc-url "$RPC_URL" \
      --chain "$CHAIN_ID" \

      "$HELPER_ADDRESS" \
      "removeLiquidity(uint256,uint256)" \
      "$MARKET_ID" \
      "$SHARES_BALANCE"
      
    echo "Liquidity removed from market $MARKET_ID"
  else
    echo "No shares to burn for market $MARKET_ID"
  fi
}

# 6. Withdraw market fees
withdraw_fees() {
  MARKET_ID=$1
  
  echo "Withdrawing fees from market $MARKET_ID..."
  
  cast send \
    --private-key "$OWNER_PRIVATE_KEY" \
    --rpc-url "$RPC_URL" \
    --chain "$CHAIN_ID" \
    "$HELPER_ADDRESS" \
    "withdrawMarketFees(uint256)" \
    "$MARKET_ID"
    
  echo "Fees withdrawn from market $MARKET_ID"
}

# 7. Get market info (view function)
get_market_info() {
  MARKET_ID=$1
  
  echo "Getting information for market $MARKET_ID..."
  
  cast call \
    --rpc-url "$RPC_URL" \
    "$HELPER_ADDRESS" \
    "getMarketInfo(uint256)(address,uint256[])" \
    "$MARKET_ID" | jq
    
  echo "Market info retrieved for market $MARKET_ID"
}

# Main execution flow
echo "Starting interactions with fpmmHelper at $HELPER_ADDRESS"

# Step 1: Create a market
MARKET_ID=$(create_market)

# Step 2: Add liquidity
add_liquidity "$MARKET_ID"

# Step 3: Buy outcome tokens
buy_outcome_tokens "$MARKET_ID"

# Step 4: Get market info after buying
get_market_info "$MARKET_ID"

# Step 5: Sell outcome tokens
sell_outcome_tokens "$MARKET_ID"

# Step 6: Get market info after selling
get_market_info "$MARKET_ID"

# Step 7: Remove liquidity
remove_liquidity "$MARKET_ID"

# Step 8: Withdraw fees
withdraw_fees "$MARKET_ID"

echo "All operations completed successfully!" 