// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.20; 
 
contract PaymentContract { 
    struct Payment { 
        address payer; 
        uint256 amount; 
        uint256 timestamp; 
        string note; 
        bool refunded;
    } 
 
    address public immutable owner; 
    uint256 public immutable deadline;
    uint256 public constant MIN_PAYMENT = 0.001 ether; 
 
    Payment[] private payments; 
    mapping(address => uint256) public totalPaidBy; 
 
    event PaymentReceived(address indexed payer, uint256 amount, string note); 
    event Withdrawn(address indexed to, uint256 amount); 
    event Refunded(uint256 indexed index, address indexed payer, uint256 amount);
 
    error NotOwner(address caller); 
    error PaymentTooLow(uint256 sent, uint256 required); 
    error InsufficientBalance(uint256 requested, uint256 available); 
    error IndexOutOfRange(uint256 index); 
    error TransferFailed(); 
    error PaymentClosed();
    error AlreadyRefunded();
    error RefundFailed();
 
    modifier onlyOwner() { 
        if (msg.sender != owner) revert NotOwner(msg.sender); 
        _; 
    } 
 
    constructor() { 
        owner = msg.sender; 
        deadline = block.timestamp + 7 days;
    } 
 
    function pay(string calldata _note) external payable { 
        if (msg.value < MIN_PAYMENT) revert PaymentTooLow(msg.value, MIN_PAYMENT); 
        if (block.timestamp > deadline) revert PaymentClosed();
 
        payments.push(Payment({ 
            payer: msg.sender, 
            amount: msg.value, 
            timestamp: block.timestamp, 
            note: _note,
            refunded:false 

        })); 
        totalPaidBy[msg.sender] += msg.value; 
 
        emit PaymentReceived(msg.sender, msg.value, _note); 
    } 
 
    function withdraw(uint256 _amount) external onlyOwner { 
uint256 available = address(this).balance; 
if (_amount > available) revert InsufficientBalance(_amount, available); 
(bool ok, ) = payable(owner).call{value: _amount}(""); 
if (!ok) revert TransferFailed(); 
emit Withdrawn(owner, _amount); 
} 
function getPayment(uint256 _index) external view returns (Payment memory) { 
if (_index >= payments.length) revert IndexOutOfRange(_index); 
return payments[_index]; 
} 
function getPaymentCount() external view returns (uint256) { 
return payments.length; 
} 
function contractBalance() external view returns (uint256) { 
return address(this).balance; 

} 

function refund(uint256 _index) external onlyOwner {

    if (_index >= payments.length) revert IndexOutOfRange(_index);
    Payment storage p = payments[_index];
    if (p.refunded) revert AlreadyRefunded();

    p.refunded = true;

    (bool ok, ) = p.payer.call{value: p.amount}("");
    if (!ok) revert RefundFailed();

    emit Refunded(_index, p.payer, p.amount);
}
} 
