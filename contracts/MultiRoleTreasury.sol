// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiRoleTreasury {
    
    bytes32 public constant ADMIN_ROLE = keccak256("ADMIN_ROLE");
    bytes32 public constant TREASURER_ROLE = keccak256("TREASURER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    
    mapping(bytes32 => mapping(address => bool)) public roles;

    uint256 public maxWithdrawal;
    bool public paused;

    
    event Deposited(address indexed from, uint256 amount);
    event Withdrawn(address indexed by, address indexed to, uint256 amount);
    event LimitChanged(uint256 oldLimit, uint256 newLimit);
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed by);
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed by);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    error NotAuthorized(bytes32 role, address account);
    error ContractPaused();
    error AlreadyPaused();
    error NotPaused();
    error ZeroAmount();
    error ZeroAddress();
    error AmountExceedsLimit(uint256 requested, uint256 limit);
    error InsufficientBalance(uint256 requested, uint256 available);
    error TransferFailed();

    modifier onlyRole(bytes32 role) {
        if (!roles[role][msg.sender]) revert NotAuthorized(role, msg.sender);
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert ContractPaused();
        _;
    }

    constructor(uint256 _maxWithdrawal) {
        roles[ADMIN_ROLE][msg.sender] = true;
        emit RoleGranted(ADMIN_ROLE, msg.sender, msg.sender);

        maxWithdrawal = _maxWithdrawal;
        emit LimitChanged(0, _maxWithdrawal);
    }

    
    function grantRole(bytes32 role, address account) external onlyRole(ADMIN_ROLE) {
        if (account == address(0)) revert ZeroAddress();
        roles[role][account] = true;
        emit RoleGranted(role, account, msg.sender);
    }

    function revokeRole(bytes32 role, address account) external onlyRole(ADMIN_ROLE) {
        roles[role][account] = false;
        emit RoleRevoked(role, account, msg.sender);
    }

    function pause() external onlyRole(PAUSER_ROLE) {
        if (paused) revert AlreadyPaused();
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyRole(PAUSER_ROLE) {
        if (!paused) revert NotPaused();
        paused = false;
        emit Unpaused(msg.sender);
    }


    receive() external payable whenNotPaused {
        emit Deposited(msg.sender, msg.value);
    }


    function withdraw(address payable to, uint256 amount)
        external
        onlyRole(TREASURER_ROLE)
        whenNotPaused
    {

        if (to == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();
        if (amount > maxWithdrawal) revert AmountExceedsLimit(amount, maxWithdrawal);
        if (amount > address(this).balance) {
            revert InsufficientBalance(amount, address(this).balance);
        }

    
        emit Withdrawn(msg.sender, to, amount);


        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert TransferFailed();
    }

    function setMaxWithdrawal(uint256 newLimit) external onlyRole(ADMIN_ROLE) {
        emit LimitChanged(maxWithdrawal, newLimit);
        maxWithdrawal = newLimit;
    }
}