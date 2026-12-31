// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.20; 
 
contract StudentRegistry { 
    enum Status { Pending, Active, Graduated, Suspended } 
 
    struct Student { 
        uint256 id; 
        string name; 
        uint8 age; 
        Status status; 
        bool exists; 
    } 
 
    address public owner; 
    mapping(uint256 => Student) private students; 
    uint256[] private studentIds; 
 
    // Events 
    event StudentRegistered(uint256 indexed id, string name, address indexed 
registeredBy); 
    event StatusChanged(uint256 indexed id, Status oldStatus, Status newStatus); 
 
    // Custom errors 
    error NotOwner(address caller); 
    error StudentAlreadyExists(uint256 id); 
    error StudentNotFound(uint256 id); 
    error InvalidAge(uint8 age); 
    error EmptyName(); 
 
    // Modifiers 
    modifier onlyOwner() { 
        if (msg.sender != owner) revert NotOwner(msg.sender); 
        _; 
    } 
 
    modifier studentExists(uint256 _id) { 
        if (!students[_id].exists) revert StudentNotFound(_id); 
        _; 
    } 
 
    constructor() { 
        owner = msg.sender; 
    } 
 
    function registerStudent(uint256 _id, string memory _name, uint8 _age) 
        public 
        onlyOwner 
    { 
        if (students[_id].exists) revert StudentAlreadyExists(_id); 
        if (bytes(_name).length == 0) revert EmptyName(); 
        if (_age < 16) revert InvalidAge(_age); 
 
        students[_id] = Student({ 
            id: _id, 
            name: _name, 
            age: _age, 
            status: Status.Pending, 
            exists: true 
        }); 
        studentIds.push(_id); 
 
        emit StudentRegistered(_id, _name, msg.sender); 
    } 
 
    function updateStatus(uint256 _id, Status _newStatus) 
        public 
        onlyOwner 
        studentExists(_id) 
    { 
        Student storage s = students[_id]; 
        Status oldStatus = s.status; 
        s.status = _newStatus; 
 
        emit StatusChanged(_id, oldStatus, _newStatus); 
    } 
 
    function getStudent(uint256 _id) 
        public 
        view 
        studentExists(_id) 
        returns (Student memory) 
    { 
        return students[_id]; 
    } 
 
    function getAllStudentIds() public view returns (uint256[] memory) { 
        return studentIds; 
    } 
 
    function getStudentCount() public view returns (uint256) { 
        return studentIds.length; 
    } 
} 