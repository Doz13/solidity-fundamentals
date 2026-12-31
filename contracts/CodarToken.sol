// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.20; 
 
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol"; 
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol"; 
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol"; 
 
contract CodarToken is ERC20, ERC20Burnable, Ownable { 
    uint256 public immutable cap; 
 
    error CapExceeded(uint256 cap, uint256 attempted); 
 
    constructor(address initialOwner, uint256 initialSupply, uint256 maxSupply) 
        ERC20("Codar Token", "CDR") 
        Ownable(initialOwner) 
    { 
        uint256 capRaw = maxSupply * 10 ** decimals(); 
        uint256 initialRaw = initialSupply * 10 ** decimals(); 
        if (initialRaw > capRaw) revert CapExceeded(capRaw, initialRaw); 
 
        cap = capRaw; 
        _mint(initialOwner, initialRaw); 
    } 
 
    function mint(address to, uint256 amount) external onlyOwner { 
        uint256 newSupply = totalSupply() + amount; 
        if (newSupply > cap) revert CapExceeded(cap, newSupply); 
        _mint(to, amount); 
    } 
} 
