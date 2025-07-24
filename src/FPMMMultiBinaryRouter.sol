// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./interfaces/IConditionalTokens.sol";
import "./interfaces/IFixedProductMarketMakerFactory.sol";
import "./interfaces/IFixedProductMarketMaker.sol";
import "./interfaces/IFPMMRouter.sol";
import "./interfaces/IFPMMMultiBinaryRouter.sol";

import "@openzeppelin/contracts/interfaces/IERC20.sol";
import "@openzeppelin-contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin-contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin-contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts/token/ERC1155/IERC1155Receiver.sol";

import "forge-std/console.sol";
/**
 * @title FPMMMultiBinaryRouter
 * @dev A helper contract to simplify interaction with FixedProductMarketMaker
 */
contract FPMMMultiBinaryRouter is
	OwnableUpgradeable,
	UUPSUpgradeable,
	IERC1155Receiver,
	IFPMMMultiBinaryRouter
{
	IFixedProductMarketMakerFactory public factory;
	IFPMMRouter public router;

	mapping(uint256 => IFPMMRouter.Market[]) public markets;
	uint256 public multiBinaryMarketsCounter;

	constructor() {
		_disableInitializers();
	}

	function initialize() public initializer {
		console.log("before initialize");
		console.log("msg.sender", msg.sender);
		__Ownable_init(msg.sender);
		__UUPSUpgradeable_init();
		factory = IFixedProductMarketMakerFactory(
			0xA0bEf6Bdb7E432be208dCbc1Dc80A8734F05Ba40
		);
		router = IFPMMRouter(0x9b4d59FF6221035bbf6CE2D233365A83ef0A8FC7);
		console.log("after initialize");
	}

	function createMultiBinaryMarket(
		address collateralToken,
		uint256 collateralAmount,
		uint256 fee,
		bytes32[] memory questionIds
	) external returns (uint256[] memory marketIds) {
		marketIds = new uint256[](questionIds.length);
		uint256 singleMarketCollateralAmount = collateralAmount /
			questionIds.length;

		if (collateralAmount > 0) {
			IERC20(collateralToken).transferFrom(
				msg.sender,
				address(this),
				collateralAmount
			);
			IERC20(collateralToken).approve(address(router), collateralAmount);
		}

		for (uint256 i = 0; i < questionIds.length; i++) {
			marketIds[i] = router.createMarket(
				collateralToken,
				singleMarketCollateralAmount,
				fee,
				questionIds[i],
				2
			);
		}

		emit MultiBinaryMarketCreated(marketIds);
	}

	function closeMultiBinaryMarket(
		ClosingMarketData[] memory marketsToClose
	) external {
		for (uint256 i = 0; i < marketsToClose.length; i++) {
			router.closeMarket(
				marketsToClose[i].questionId,
				marketsToClose[i].outcomeIndexToPayout,
				marketsToClose[i].marketId
			);
		}
	}

	function _authorizeUpgrade(
		address newImplementation
	) internal override onlyOwner {}

	function onERC1155Received(
		address /*operator*/,
		address /*from*/,
		uint256 /*id*/,
		uint256 /*value*/,
		bytes calldata /*data*/
	) public virtual override returns (bytes4) {
		return this.onERC1155Received.selector;
	}

	function onERC1155BatchReceived(
		address /*operator*/,
		address /*from*/,
		uint256[] calldata /*ids*/,
		uint256[] calldata /*values*/,
		bytes calldata /*data*/
	) public virtual override returns (bytes4) {
		return this.onERC1155BatchReceived.selector;
	}

	function supportsInterface(
		bytes4 interfaceId
	) public view virtual override returns (bool) {
		return
			interfaceId == type(IERC1155Receiver).interfaceId ||
			interfaceId == 0x01ffc9a7; // ERC165 interface ID
	}
}
