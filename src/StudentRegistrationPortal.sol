// SPDX-License-Identifier: MIT

pragma solidity ^0.8.28;

contract StudentRegistrationPortal {
    enum StudentStatus {
        Pending,
        Approved,
        Rejected
    }

    struct Student {
        string name;
        string studentId;
        string department;
        uint256 year;
        string email;
        StudentStatus status;
        uint256 registeredAt;
    }

    address public owner;
    uint256 private _studentCount;

    mapping(address => Student) private _students;
    mapping(string => bool) private _studentIdExists;
    address[] private _registeredStudents;

    event StudentRegistered(
        address indexed studentAddress,
        string studentId,
        string name,
        string department
    );

    event StudentStatusUpdated(
        address indexed studentAddress,
        StudentStatus previousStatus,
        StudentStatus newStatus
    );

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function registerStudent(
        string memory name,
        string memory studentId,
        string memory department,
        uint256 year,
        string memory email
    ) external {
        require(bytes(name).length > 0, "Name is required");
        require(bytes(studentId).length > 0, "Student ID is required");
        require(bytes(department).length > 0, "Department is required");
        require(bytes(email).length > 0, "Email is required");
        require(year > 0, "Year must be greater than zero");
        require(!_exists(msg.sender), "Student already registered");
        require(!_studentIdExists[studentId], "Student ID already exists");

        Student storage newStudent = _students[msg.sender];
        newStudent.name = name;
        newStudent.studentId = studentId;
        newStudent.department = department;
        newStudent.year = year;
        newStudent.email = email;
        newStudent.status = StudentStatus.Pending;
        newStudent.registeredAt = block.timestamp;

        _studentIdExists[studentId] = true;
        _registeredStudents.push(msg.sender);
        _studentCount++;

        emit StudentRegistered(msg.sender, studentId, name, department);
    }

    function approveStudent(address studentAddress) external onlyOwner {
        _updateStudentStatus(studentAddress, StudentStatus.Approved);
    }

    function rejectStudent(address studentAddress) external onlyOwner {
        _updateStudentStatus(studentAddress, StudentStatus.Rejected);
    }

    function getStudent(address studentAddress)
        external
        view
        returns (
            string memory name,
            string memory studentId,
            string memory department,
            uint256 year,
            string memory email,
            StudentStatus status,
            uint256 registeredAt
        )
    {
        require(_exists(studentAddress), "Student not found");

        Student storage student = _students[studentAddress];
        return (
            student.name,
            student.studentId,
            student.department,
            student.year,
            student.email,
            student.status,
            student.registeredAt
        );
    }

    function getAllStudents() external view returns (address[] memory) {
        return _registeredStudents;
    }

    function getStudentCount() external view returns (uint256) {
        return _studentCount;
    }

    function isRegistered(address studentAddress) external view returns (bool) {
        return _exists(studentAddress);
    }

    function getStudentStatus(address studentAddress) external view returns (StudentStatus) {
        require(_exists(studentAddress), "Student not found");
        return _students[studentAddress].status;
    }

    function _updateStudentStatus(address studentAddress, StudentStatus newStatus) internal {
        require(_exists(studentAddress), "Student not found");

        Student storage student = _students[studentAddress];
        StudentStatus previousStatus = student.status;

        require(previousStatus != newStatus, "Status already set");

        student.status = newStatus;

        emit StudentStatusUpdated(studentAddress, previousStatus, newStatus);
    }

    function _exists(address studentAddress) internal view returns (bool) {
        return bytes(_students[studentAddress].studentId).length > 0;
    }
}
