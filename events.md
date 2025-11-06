# Events from FPMMRouterV2.sol

## Buy Event
```solidity
event TokensBought(
    uint256 indexed marketId,
    uint256 outcomeIndex,
    uint256 investment,
    uint256 tokensBought
);
```

## Sell Event
```solidity
event TokensSold(
    uint256 indexed marketId,
    uint256 outcomeIndex,
    uint256 tokensSold,
    uint256 returnAmount
);
```

## Create Market Event
```solidity
event MarketCreated(
    uint256 indexed marketId,
    address market,
    bytes32[] conditionIds
);
```

## Close Market Event
```solidity
event MarketClosed(uint256 indexed marketId, uint256 timestamp);
```

## Additional Event
```solidity
event LiquidityAdded(
    uint256 indexed marketId,
    uint256 amount,
    uint256 sharesMinted
);

event LiquidityRemoved(uint256 indexed marketId, uint256 sharesRemoved);

event RewardsClaimed(
    address indexed user,
    uint256 indexed marketId,
    uint256 indexed outcomeIndex,
    uint256 collateralAmount
);

event MultiBinaryMarketCreated(uint256[] marketIds);
```
