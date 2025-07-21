QUESTION_ID=$(cast keccak "vvbvvv market vbquestion")



cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
  0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 10000000000000000000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

# Approve the actual collateral token that will be used
cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
  0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 10000000000000000000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "createMarket(address,uint256,uint256,bytes32,uint256)(uint256)" \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  1111110 \
  10 \
  0xe6b582d4702800a323be41014f111c682cee349919f0b4fb9f13a2eea8d9f686 \
  2 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --gas-limit 5000000
  # --gas-limit 1000000
  # --trace
  # --nonce 17
0x6bf851bd87f119ab7645f3c7ae096277694c47dd95e27511aabc18e3b0217b36

cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "buyOutcomeTokens(uint256,uint256,uint256,uint256,address)(uint256)" \
  33 \
  100000000000000000000 \
  0 \
  1 \
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  # --gas-limit 1000000 


cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



# Approve ERC1155 tokens (outcome tokens) for FPMMRouter
cast send 0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE "setApprovalForAll(address,bool)" \
  0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 \
  true \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "sellOutcomeTokens(uint256,uint256,uint256,uint256,address)" \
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
  0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "claimDailyRewards(address,address,uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  1000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --gas-limit 1000000



router=0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7
rewarder=0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716
Points=0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38
user=0x73B3D9edb878790Acba50be42A430E334653E59F
owner=0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6
conditionalTokens=0xf45C9a731f04dbF1E2ca8cb9e5F90ee6D1A781fE

cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "createMarket(address,uint256,uint256,bytes32,uint256)(uint256)" \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  100000000000000000000 \
  10 \
  0xf67d33ae5ea6922581022ec70540212bfe0e172b1c481442ad684ef4a39da76e \
  2 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
  0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 10000000000000000000000000000000000000 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --private-key 0x6b212681e48d0c97d44c1a7e6bef1a50c9f8fb4f4570d7e7d5e74b090f6bdd10


cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "deposit(uint256)" \
  10000000000000000000000000000000 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac


cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "balanceOf(address)(uint256)" \
  0x73B3D9edb878790Acba50be42A430E334653E59F \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "buyOutcomeTokens(uint256,uint256,uint256,uint256,address)(uint256)" \
  6 \
  1000 \
  0 \
  1 \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "balanceOf(address)(uint256)" \
  0x73B3D9edb878790Acba50be42A430E334653E59F \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


		uint256 marketId,
		uint256 returnAmount,
		uint256 outcomeIndex,
		uint256 maxOutcomeTokensToSell,
		address seller
cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "sellOutcomeTokens(uint256,uint256,uint256,uint256,address)" \
  54 \
  10000 \
  0 \
  149999999999999998747 \
  0x73B3D9edb878790Acba50be42A430E334653E59F \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --gas-limit 1000000

cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "getAllMarketsBalances(address,uint256)(uint256)" \
  0x73B3D9edb878790Acba50be42A430E334653E59F \
  54 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast call 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "marketPositionIds(uint256)(uint256[])" \
  54 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "transferOutcomeTokens(uint256,uint256)" 



cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "allUsersBalances()((address,uint256)[])" \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "removeFromAllUsers(address)" \
  0xd19D86548e6A9275013fE1fE56e78992D746E8C8 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "getAllUsersLength()(uint256)" \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "allUsers(uint256)(address)" \
  1 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

  

cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "deposit(uint256)" \
  100000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "addToWhitelist(address)" \
  0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "addToWhitelist(address)" \
  0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast call 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "CONDITIONAL_TOKENS()(address)" --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


conditionalTokens

0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6



cast call 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "whitelist(uint256)(address)" 0 --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "initialize5()" \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast call 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "owner()(address)" --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61





	function closeMarket(
		bytes32 questionId,
		uint256 outcomeIndex,
		uint256 marketId
	)

2025-07-21 08:01:45.804 DEBUG blockchain/service.go:376 Closing market on blockchain: questionId=0x47995192ca9b77c19e842cebafd438e8888d379c6abef057f069292200247e8f, outcomeIndex=0, marketId=21
cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "closeMarket(bytes32,uint256,uint256)" \
  0x47995192ca9b77c19e842cebafd438e8888d379c6abef057f069292200247e8f \
  0 \
  21 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




	function buyOutcomeTokens(
		uint256 marketId,
		uint256 investmentAmount,
		uint256 outcomeIndex,
		uint256 minOutcomeTokensToBuy,
		address buyer
	)


cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "buyOutcomeTokens(uint256,uint256,uint256,uint256,address)(uint256)" \
  13 \
  10000000 \
  0 \
  1 \
  0x73B3D9edb878790Acba50be42A430E334653E59F \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



		address userAddress;
		uint256 balance;
		uint256 market;
		uint256[] outcomeTokens;

cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "getUserMarketOutcomeTokens(address,uint256)(uint256[10])" \
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 33 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "sellOutcomeTokens(uint256,uint256,uint256,uint256,address)" \
  33 \
  201980349464409724946 \
  0 \
  1 \
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \



