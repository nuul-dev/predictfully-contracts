QUESTION_ID=$(cast keccak "vvbvvv market vbquestion")



cast send 0xCfe0250863A390D1Df6f4a1ebe689Cd0B17Fc5D7 "approve(address,uint256)" \
  0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 10000000000000000000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

# Approve the actual collateral token that will be used
cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
  0x0A71f8667D67ca37f4617389ee407978e94971F0 10000000000000000000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 "createMarket(address,uint256,uint256,address,bytes32,uint256)(uint256)" \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  100000000000000000000 \
  10 \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  0x4a07a60354cddb045639e1beed357ab7059e721e0d47f502427341e0ffff7a56 \
  2 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  # --gas-limit 1000000
  # --trace
  # --nonce 17
0x6bf851bd87f119ab7645f3c7ae096277694c47dd95e27511aabc18e3b0217b36

cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 "buyOutcomeTokens(uint256,uint256,uint256,uint256)(uint256)" \
  8 \
  1000000000000000000 \
  0 \
  1 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
#   --gas-limit 1000000 \


cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



# Approve ERC1155 tokens (outcome tokens) for FPMMRouter
cast send 0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE "setApprovalForAll(address,bool)" \
  0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 \
  true \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast send 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 "sellOutcomeTokens(uint256,uint256,uint256,uint256,address)" \
  8 \
  50000000000 \
  0 \
  50000000000000000000000000 \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --gas-limit 1000000
  # --trace
echo "outcomeTokensSold"

cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61










# cast call 0x488e8d1663899218004346dE1FB3BbB04512BAB4 "addLiquidity(uint256,uint256,uint256[])" \
#   7 \
#   100000000000000 \
#   "[50, 50]" \
#   --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
#   --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
#   --gas-limit 1000000 \
#   --nonce 20 \
#   --trace



# cast call 0x79F9Dd24E67f9875810AC5058bfB029F703EbD17 "balanceOf(address)" \
#  0x66a55d8ca4A64Ab4d23EF8421cf6A37bBf6Fe4D8 \
#  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
#  --trace

0x73B3D9edb878790Acba50be42A430E334653E59F


cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast send 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 "claimDailyRewards(address,address,uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  1000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --gas-limit 1000000