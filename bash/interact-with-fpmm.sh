QUESTION_ID=$(cast keccak "vvbvvv market vbquestion")



cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
  0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 10000000000000000000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

# Approve the actual collateral token that will be used
cast send 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "approve(address,uint256)" \
  0x0E1392C972539d3fE6c01e75CC9ABc3f8187BAEe 10000000000000000000000000000000000000000 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61

cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "buyOutcomeTokens(uint256,uint256,uint256,uint256,address)(uint256)" \
  83 \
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




cast call 0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 "balanceOf(address)(uint256)" \
  0x79A2e38074E0D904Ad4a43B14839CE8827A5ECF6 \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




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
  0xd4d309a9c4f56ae6910a8c743258d72058efbc76025352245285800f8b019944 \
  2 \
  --private-key 0x9a2d403ef645b5c1730df00b621878706daaa443cf0c0e9c8f9431641e17045d \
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
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 \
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
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 \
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
  40 \
  10000000 \
  1 \
  1 \
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



		address userAddress;
		uint256 balance;
		uint256 market;
		uint256[] outcomeTokens;

cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "getUserMarketOutcomeTokens(address,uint256)(uint256[10])" \
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 35 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "sellOutcomeTokens(uint256,uint256,uint256,uint256,address)" \
  35 \
  49695605588935 \
  1 \
  1 \
  0xEa7a0DE0285a4a49f191d4B6E1C3E63731736C34 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast call 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "REWARDER()(address)" --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



1975259090043784504092
1975259090043784504064

1975259090043778326345



cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "addToWhitelist(address)" 0x0E1392C972539d3fE6c01e75CC9ABc3f8187BAEe \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac

		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIds


cast send 0x0E1392C972539d3fE6c01e75CC9ABc3f8187BAEe "createMultiBinaryMarket(address,uint256,uint256,bytes32[])(uint256[])" \
  0x8FF6696a952ba4c579D0278Dd0e9eCEF48dFad38 \
  100000000000000000000 \
  0 \
  "[0x7d87dd8cec55c5a197a88569a3f33653aa58ef46fe72c0b2f68f83a821d7d021,0xdb75bfeb556dc895c760f0b92308a8ba1b2567556d34b56336cbe7b137d9987d,0x82b34631ad067fdf46cab9d7f8f7be54c271e8bdf9f3d268169097cd699d4564]" \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


	struct closingMarketData {
		bytes32 questionId;
		uint256 outcomeIndexToPayout;
		uint256 marketId;
	}

cast send 0x0E1392C972539d3fE6c01e75CC9ABc3f8187BAEe "closeMultiBinaryMarket((bytes32,uint256,uint256)[])" \
  "[(0x7d87dd8cec55c5a197a88569a3f33653aa58ef46fe72c0b2f68f83a821d7d021,1,83),(0xdb75bfeb556dc895c760f0b92308a8ba1b2567556d34b56336cbe7b137d9987d,1,84),(0x82b34631ad067fdf46cab9d7f8f7be54c271e8bdf9f3d268169097cd699d4564,0,85)]" \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61



cast send 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "addToWhitelist(address)" \
  0x9D9Fa64Bd35F06c9F0e9598a7dF93c31d72D14Ce \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61





0x5391251598d170C00db36541D1d0BEA7A1d34394


cast call 0x672f1f28f32fE78b4E797CEe4b71eEFaE4259716 "getUserMarketOutcomeTokens(address, uint256)(uint256[10])" \
  0x5391251598d170C00db36541D1d0BEA7A1d34394 \
  215 \
  --rpc-url https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "buyOutcomeTokens(uint256,uint256,uint256,uint256,address)(uint256)" \
  215 \
  100000000000000000000 \
  0 \
  1 \
  0x5391251598d170C00db36541D1d0BEA7A1d34394 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


		uint256 marketId,
		uint256 outcomeTokensToSell,
		uint256 outcomeIndex,
		uint256 minReturnAmount,
		address seller

cast send 0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7 "sellOutcomeTokens(uint256,uint256,uint256,uint256,address)" \
  215 \
  188379204892966360855 \
  0 \
  1 \
  0x5391251598d170C00db36541D1d0BEA7A1d34394 \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61


cast send 0x0E1392C972539d3fE6c01e75CC9ABc3f8187BAEe "closeMultiBinaryMarket((bytes32,uint256,uint256)[])" \
  "[(0xb0915d72a274dd143b837d871bf23859525ce7528ad7c70098155bd16dd052fa,0,266),(0x42ae676f3b855c199621935e56dd8c4515c1fbcfc7641195d1a1d66754f1cd09,1,265),(0x8c96bcdef794817fdf739456cb8e002fcbaf3554ac496f00bd272e4b65a2a50a,1,264),(0xb4d5fa2c080882064c47fbf7e23b6ac54ce35e547d6a0afe61524b0ce3308c85,1,267)]" \
  --private-key 0x5d31f7735050af1aca5a64f676e710dcfa25a142314c5d53ec5785b99829daac \
  --rpc-url  https://avax-fuji.g.alchemy.com/v2/ukO_Tn1Pdh0xN8tTH58kPF0eF5Kaoe61




  [
    {
        "contract_id": 266,
        "outcome_index": 0,
        "question_id": "0xb0915d72a274dd143b837d871bf23859525ce7528ad7c70098155bd16dd052fa"
    },
    {
        "contract_id": 265,
        "outcome_index": 1,
        "question_id": "0x42ae676f3b855c199621935e56dd8c4515c1fbcfc7641195d1a1d66754f1cd09"
    },
    {
        "contract_id": 264,
        "outcome_index": 1,
        "question_id": "0x8c96bcdef794817fdf739456cb8e002fcbaf3554ac496f00bd272e4b65a2a50a"
    },
    {
        "contract_id": 267,
        "outcome_index": 1,
        "question_id": "0xb4d5fa2c080882064c47fbf7e23b6ac54ce35e547d6a0afe61524b0ce3308c85"
    }
]