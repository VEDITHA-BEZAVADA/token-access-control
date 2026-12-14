# Token and Access Control (ERC-20)

An ERC-20 standard token (`CampusToken` / `CMP`) implementing OpenZeppelin's `AccessControl` and `ERC20Pausable` extensions to enforce strict role-based permissions.

## Roles & Restrictions
- **`DEFAULT_ADMIN_ROLE`**: Authorized to grant and revoke roles (`grantRole`, `revokeRole`).
- **`MINTER_ROLE`**: Authorized to mint new tokens (`mint(address to, uint256 amount)`). Unauthorized callers revert with `AccessControlUnauthorizedAccount`.
- **`PAUSER_ROLE`**: Authorized to pause and unpause token transfers (`pause()`, `unpause()`). Unauthorized callers revert with `AccessControlUnauthorizedAccount`.

## Repository Structure
- `contracts/contracts.sol` — ERC-20 token (`RoleBasedToken`) with role-based minting and pausing restrictions.
- `tests/RoleBasedToken_test.sol` — Unit test suite verifying ERC-20 compliance, authorized role actions, and unauthorized revert paths.

## How to Run Tests (Remix IDE)
1. Open [Remix IDE](https://remix.ethereum.org/) and load `contracts/contracts.sol` and `tests/RoleBasedToken_test.sol`.
2. Activate the **Solidity Unit Testing** plugin from the Plugin Manager.
3. Select `tests/RoleBasedToken_test.sol` and click **Run** to execute all 6 unit tests.
