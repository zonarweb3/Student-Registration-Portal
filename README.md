# Student Registration Portal

A Solidity smart contract for managing student enrollment and approval status on-chain.

## Deployed address

### 0x825e2C644251b606C5442D8541872A068926E3B1



## Overview

The `StudentRegistrationPortal` contract allows a student to register with their personal details and lets an authorized owner approve or reject that registration. The contract keeps a record of unique student IDs and exposes read-only functions for retrieving student information and status.

## Features

- Student self-registration
- Unique student ID enforcement
- Owner-controlled approval and rejection flow
- Status tracking with `Pending`, `Approved`, and `Rejected`
- Immutable event logging for registrations and status changes
- Count and lookup functions for the registered student list

## Contract

File: `contracts/StudentRegistrationPortal.sol`

### Main functions

- `registerStudent(...)`
- `approveStudent(address studentAddress)`
- `rejectStudent(address studentAddress)`
- `getStudent(address studentAddress)`
- `getAllStudents()`
- `getStudentCount()`
- `getStudentStatus(address studentAddress)`

### Status enum

```solidity
enum StudentStatus {
    Pending,
    Approved,
    Rejected
}
```

## Deployment

From the project root:

```bash
npx hardhat compile
```

To deploy locally:

```bash
npx hardhat ignition deploy ignition/modules/Counter.ts
```

If you want to deploy to a live network, add the required environment variables and use the target network configured in `hardhat.config.ts`.

## Example usage

```solidity
StudentRegistrationPortal portal = StudentRegistrationPortal(0xYourContractAddress);

portal.registerStudent(
    "Alice Johnson",
    "2024001",
    "Computer Science",
    2024,
    "alice@school.edu"
);

portal.approveStudent(studentAddress);
```

## Security notes

- The owner is set in the constructor and is the only address allowed to change student status.
- Student IDs are checked to prevent duplicates.
- Each registration emits an event for auditing and off-chain indexing.

## Project setup

```bash
npm install
npx hardhat compile
```

## License

MIT
