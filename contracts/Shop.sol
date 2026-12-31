// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.20; 
 
interface IPaymentContract { 
function pay(string calldata _note) external payable; 
} 
contract Shop { 
IPaymentContract public immutable paymentContract; 
constructor(address _paymentContract) { 
paymentContract = IPaymentContract(_paymentContract); 
} 
function buyItem() external payable { 
paymentContract.pay{value: msg.value}("Shop purchase"); 
} 
} 
