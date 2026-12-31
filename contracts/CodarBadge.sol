// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.20; 
import "@openzeppelin/contracts/token/ERC721/ERC721.sol"; 
import "@openzeppelin/contracts/access/Ownable.sol"; 
contract CODARBadge is ERC721, Ownable { 
uint256 private _nextTokenId; 
constructor() 
ERC721("CODAR Learning Badge", "CODAR") 
Ownable(msg.sender) 
{} 
function mint(address recipient) 
external 
onlyOwner 
returns (uint256) 
{ 
uint256 tokenId = _nextTokenId; 
_nextTokenId++; 
_safeMint(recipient, tokenId); 
return tokenId; 

} 
function burn(uint256 tokenId) external { 
require( 
ownerOf(tokenId) == msg.sender, 
"Only token owner can burn" 
); 
_burn(tokenId); 
} 
function tokenURI(uint256 tokenId) 
public 
view 
override 
returns (string memory) 
{ 
_requireOwned(tokenId); 
return "ipfs://bafy.../metadata.json"; 
} 
} 