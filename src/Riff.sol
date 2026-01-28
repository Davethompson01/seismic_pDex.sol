// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "solmate/utils/ReentrancyGuard.sol";
import "./pDex.sol";

contract Riff is ReentrancyGuard {
    /*//////////////////////////////////////////////////////////////
                            CONSTANTS
    //////////////////////////////////////////////////////////////*/

    uint256 public constant FEE_NUMERATOR = 997; // 0.3% fee
    uint256 public constant FEE_DENOMINATOR = 1000;

    /*//////////////////////////////////////////////////////////////
                            TOKEN STORAGE
    //////////////////////////////////////////////////////////////*/

    pDex public baseAsset;
    pDex public quoteAsset;

    /*//////////////////////////////////////////////////////////////
                            AMM STORAGE
    //////////////////////////////////////////////////////////////*/

    address public adminAddress;
    address public violinAddress;

    uint256 public wad;

    uint256 public baseReserve;
    uint256 public quoteReserve;

    /*//////////////////////////////////////////////////////////////
                            EVENTS
    //////////////////////////////////////////////////////////////*/

    event Swap(
        address indexed sender,
        address indexed tokenIn,
        address indexed tokenOut,
        uint256 amountIn,
        uint256 amountOut
    );

    /*//////////////////////////////////////////////////////////////
                            MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier onlyViolinListener() {
        require(msg.sender == violinAddress, "No violin access");
        _;
    }

    /*//////////////////////////////////////////////////////////////
                            CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    constructor(
        pDex _baseAsset,
        pDex _quoteAsset,
        uint256 _wad,
        address _adminAddress,
        address _violinAddress
    ) {
        baseAsset = _baseAsset;
        quoteAsset = _quoteAsset;
        wad = _wad;
        adminAddress = _adminAddress;
        violinAddress = _violinAddress;
    }

    /*//////////////////////////////////////////////////////////////
                            AMM LOGIC
    //////////////////////////////////////////////////////////////*/

    function addLiquidity(uint256 baseAmount, uint256 quoteAmount) external {
        require(baseAmount > 0 && quoteAmount > 0, "Zero liquidity");

        baseReserve += baseAmount;
        quoteReserve += quoteAmount;

        baseAsset.transferFrom(msg.sender, address(this), baseAmount);
        quoteAsset.transferFrom(msg.sender, address(this), quoteAmount);
    }

    /**
     * @param baseIn amount of base token in (0 if swapping quote → base)
     * @param quoteIn amount of quote token in (0 if swapping base → quote)
     * @param minOut slippage protection
     */
    function swap(
        uint256 baseIn,
        uint256 quoteIn,
        uint256 minOut
    ) external nonReentrant {
        require(baseReserve > 0 && quoteReserve > 0, "No liquidity");

        uint256 amountOut;

        if (baseIn > 0) {
            (amountOut, baseReserve, quoteReserve) =
                _swap(baseAsset, quoteAsset, baseReserve, quoteReserve, baseIn);

            require(amountOut >= minOut, "Slippage exceeded");

            emit Swap(msg.sender, address(baseAsset), address(quoteAsset), baseIn, amountOut);
        }

        if (quoteIn > 0) {
            (amountOut, quoteReserve, baseReserve) =
                _swap(quoteAsset, baseAsset, quoteReserve, baseReserve, quoteIn);

            require(amountOut >= minOut, "Slippage exceeded");

            emit Swap(msg.sender, address(quoteAsset), address(baseAsset), quoteIn, amountOut);
        }
    }

    function _swap(
        pDex tokenIn,
        pDex tokenOut,
        uint256 reserveIn,
        uint256 reserveOut,
        uint256 amountIn
    ) internal returns (uint256 amountOut, uint256 reserveInNew, uint256 reserveOutNew) {
        require(amountIn > 0, "Zero input");

        uint256 amountInWithFee =
            (amountIn * FEE_NUMERATOR) / FEE_DENOMINATOR;

        // Constant product formula
        uint256 numerator = reserveOut * amountInWithFee;
        uint256 denominator = reserveIn + amountInWithFee;

        amountOut = numerator / denominator;

        reserveInNew = reserveIn + amountIn;
        reserveOutNew = reserveOut - amountOut;

        tokenIn.transferFrom(msg.sender, address(this), amountIn);
        tokenOut.transfer(msg.sender, amountOut);
    }

    function getPrice() external view onlyViolinListener returns (uint256) {
        require(quoteReserve > 0, "No liquidity");
        return (baseReserve * wad) / quoteReserve;
    }
}
