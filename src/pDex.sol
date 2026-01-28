// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity ^0.8.13;

import "./SRC20.sol";

contract pDex is SRC20 {
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals
    ) SRC20(_name, _symbol, _decimals) {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}
// 