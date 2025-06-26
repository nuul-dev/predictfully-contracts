# Предположим, что:
# - Адрес контракта FPMMHelper: 0x123...
# - Адрес токена обеспечения (USDC): 0xabc...
# - Комиссия (0.5%): 500
# - Оракул: 0xdef... (часто это адрес владельца)
# - QuestionID: keccak256("Will test testing test")
# - Количество исходов: 2

# Сначала вычислим questionId
QUESTION_ID=$(cast keccak "Firstasdasdasdss123asdadzxsdsc market question")



# cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
# 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 10000000000000000000000000000\
#   --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
#   --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


# Затем отправим транзакцию
# cast send 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 "createMarket(address,uint256,uint256,address,bytes32,uint256) returns(uint256)" \
#   0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
#   10000 \
#   10 \
#   0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
#   $QUESTION_ID \
#   2 \
#   --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
#   --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
#   --gas-limit 1000000
  # --trace
  # --nonce 17




	# function buyOutcomeTokens(
	# 	uint256 marketId,
	# 	uint256 investmentAmount,
	# 	uint256 outcomeIndex,
	# 	uint256 minOutcomeTokensToBuy
	# ) external virtual returns (uint256 outcomeTokensBought) {

cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x35fF5e3E7d9631b29D6b338e5F42Ac70c74b8976 "buyOutcomeTokens(uint256,uint256,uint256,uint256)(uitn256)" \
  5 \
  30000000000000000000 \
  0 \
  1 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --gas-limit 1000000 \


cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


# cast call 0x488e8d1663899218004346dE1FB3BbB04512BAB4 "addLiquidity(uint256,uint256,uint256[])" \
#   2 \
#   100000000 \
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