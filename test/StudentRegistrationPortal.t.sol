// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {StudentRegistrationPortal} from "./StudentRegistrationPortal.sol";

contract StudentRegistrationPortalTest is Test {
    StudentRegistrationPortal portal;

    address owner = address(this);
    address student1 = address(0xA11CE);
    address student2 = address(0xB0B);

    function setUp() public {
        portal = new StudentRegistrationPortal();
    }

    function testRegisterStudentStoresData() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        (
            string memory name,
            string memory studentId,
            string memory department,
            uint256 year,
            string memory email,
            StudentRegistrationPortal.StudentStatus status,
            uint256 registeredAt
        ) = portal.getStudent(student1);

        assertEq(name, "Alice Johnson");
        assertEq(studentId, "2024001");
        assertEq(department, "Computer Science");
        assertEq(year, 2024);
        assertEq(email, "alice@school.edu");
        assertEq(uint256(status), uint256(StudentRegistrationPortal.StudentStatus.Pending));
        assertGt(registeredAt, 0);
        assertEq(portal.getStudentCount(), 1);
        assertTrue(portal.isRegistered(student1));
    }

    function testRegisterStudentWithDuplicateAddressReverts() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        vm.prank(student1);
        vm.expectRevert("Student already registered");
        portal.registerStudent(
            "Alice Johnson",
            "2024002",
            "Mathematics",
            2025,
            "alice2@school.edu"
        );
    }

    function testRegisterStudentWithDuplicateStudentIdReverts() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        vm.prank(student2);
        vm.expectRevert("Student ID already exists");
        portal.registerStudent(
            "Bob Smith",
            "2024001",
            "Physics",
            2024,
            "bob@school.edu"
        );
    }

    function testOwnerCanApproveStudent() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        portal.approveStudent(student1);

        assertEq(
            uint256(portal.getStudentStatus(student1)),
            uint256(StudentRegistrationPortal.StudentStatus.Approved)
        );
    }

    function testOwnerCanRejectStudent() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        portal.rejectStudent(student1);

        assertEq(
            uint256(portal.getStudentStatus(student1)),
            uint256(StudentRegistrationPortal.StudentStatus.Rejected)
        );
    }

    function testNonOwnerCannotApproveStudent() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        vm.prank(student2);
        vm.expectRevert("Only owner can perform this action");
        portal.approveStudent(student1);
    }

    function testCannotSetSameStatusTwice() public {
        vm.prank(student1);
        portal.registerStudent(
            "Alice Johnson",
            "2024001",
            "Computer Science",
            2024,
            "alice@school.edu"
        );

        portal.approveStudent(student1);

        vm.expectRevert("Status already set");
        portal.approveStudent(student1);
    }
}
