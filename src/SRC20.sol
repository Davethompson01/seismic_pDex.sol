// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity ^0.8.13;

interface ISRC20 {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function decimals() external view returns (uint8);

    function balanceOf(address) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

abstract contract SRC20 is ISRC20 {
    string public name;
    string public symbol;
    uint8 public immutable decimals;

    uint256 internal totalSupply;
    mapping(address => uint256) internal balance;
    mapping(address => mapping(address => uint256)) internal allowance;

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
    }

    function balanceOf(address user) public view returns (uint256) {
        return balance[user];
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        balance[msg.sender] -= amount;
        balance[to] += amount;
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed != type(uint256).max) {
            allowance[from][msg.sender] = allowed - amount;
        }

        balance[from] -= amount;
        balance[to] += amount;
        return true;
    }

    function _mint(address to, uint256 amount) internal {
        totalSupply += amount;
        balance[to] += amount;
    }

    
}
