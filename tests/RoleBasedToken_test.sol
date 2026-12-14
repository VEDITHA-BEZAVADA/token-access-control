// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "remix_tests.sol";
import "remix_accounts.sol";
import "../contracts/contracts.sol";

contract RoleBasedTokenTest {
    RoleBasedToken token;
    address admin;
    address minter;
    address pauser;
    address user;
    address attacker;

    function beforeEach() public {
        admin = address(this);
        minter = TestsAccounts.getAccount(1);
        pauser = TestsAccounts.getAccount(2);
        user = TestsAccounts.getAccount(3);
        attacker = TestsAccounts.getAccount(4);

        token = new RoleBasedToken(admin, minter, pauser);
    }

    function testTokenMetadataAndTransfer() public {
        Assert.equal(token.name(), "CampusToken", "Token name should be CampusToken");
        Assert.equal(token.symbol(), "CMP", "Token symbol should be CMP");

        token.grantRole(token.MINTER_ROLE(), address(this));
        token.mint(user, 1000);

        Assert.equal(token.balanceOf(user), 1000, "User should hold 1000 CMP");
    }

    function testAuthorizedMintSucceeds() public {
        token.grantRole(token.MINTER_ROLE(), address(this));
        token.mint(user, 500);
        Assert.equal(token.balanceOf(user), 500, "Authorized minter should mint 500 tokens");
    }

    function testUnauthorizedMintReverts() public {
        try token.mint(attacker, 500) {
            Assert.ok(false, "Unauthorized mint should have reverted");
        } catch {
            Assert.ok(true, "Unauthorized mint reverted as expected");
        }
    }

    function testUnauthorizedPauseReverts() public {
        try token.pause() {
            Assert.ok(false, "Unauthorized pause should have reverted");
        } catch {
            Assert.ok(true, "Unauthorized pause reverted as expected");
        }
    }

    function testAuthorizedPauseBlocksTransfers() public {
        token.grantRole(token.MINTER_ROLE(), address(this));
        token.grantRole(token.PAUSER_ROLE(), address(this));

        token.mint(address(this), 1000);
        token.pause();

        try token.transfer(user, 100) {
            Assert.ok(false, "Transfer while paused should revert");
        } catch {
            Assert.ok(true, "Transfer while paused reverted as expected");
        }

        token.unpause();
        bool sent = token.transfer(user, 100);
        Assert.ok(sent, "Transfer after unpause should succeed");
        Assert.equal(token.balanceOf(user), 100, "User should receive 100 CMP");
    }

    function testUnauthorizedRoleGrantReverts() public {
        bytes32 adminRole = token.DEFAULT_ADMIN_ROLE();
        bytes32 minterRole = token.MINTER_ROLE();

        token.renounceRole(adminRole, address(this));

        try token.grantRole(minterRole, attacker) {
            Assert.ok(false, "Non-admin grantRole should have reverted");
        } catch {
            Assert.ok(true, "Non-admin grantRole reverted as expected");
        }
    }
}
