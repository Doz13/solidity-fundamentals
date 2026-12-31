// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.20; 
import "@openzeppelin/contracts/access/Ownable.sol"; 
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
contract CODARCertificate is ERC721URIStorage, Ownable { 
uint256 private _nextTokenId; 
constructor() 
ERC721("CODAR Certificate", "CODARC") 
Ownable(msg.sender) 
{} 
function mint(address recipient ,string calldata uri) 
external 
onlyOwner 
returns (uint256) 
{ 
uint256 tokenId = _nextTokenId; 
_nextTokenId++; 
_safeMint(recipient, tokenId); 
_setTokenURI(tokenId,uri);

return tokenId; 

} 
function burn(uint256 tokenId) external { 
require( 
ownerOf(tokenId) == msg.sender, 
"Only token owner can burn" 
); 
_burn(tokenId); 
} 

} 