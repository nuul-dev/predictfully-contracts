# Предположим, что:
# - Адрес контракта FPMMHelper: 0x123...
# - Адрес токена обеспечения (USDC): 0xabc...
# - Комиссия (0.5%): 500
# - Оракул: 0xdef... (часто это адрес владельца)
# - QuestionID: keccak256("Will test testing test")
# - Количество исходов: 2

# Сначала вычислим questionId
QUESTION_ID=$(cast keccak "Will test testing test")

# Затем отправим транзакцию
cast send 0x4eaB29997D332A666c3C366217Ab177cF9A7C436 "createMarket(address,uint256,address,bytes32,uint256)" \
  0xB97EF9Ef8734C71904D8002F8b6Bc66Dd9c48a6E \
  500 \
  0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 \
  $QUESTION_ID \
  2 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
  --rpc-url http://localhost:8545