
package com.finguard.financial.model;

import com.finguard.financial.enums.AccountType;
import com.finguard.financial.enums.model.Account;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class AccountTest {

    @Test
    void shouldCreateAccount() {
        Account account = new Account(
                "ACC-001",
                "Cash",
                AccountType.ASSET
        );

        assertEquals("ACC-001", account.getId());
        assertEquals("Cash", account.getName());
        assertTrue(account.isActive());
    }

    @Test
    void shouldRejectEmptyName() {
        assertThrows(
                IllegalArgumentException.class,
                () -> new Account("ACC-001", "", AccountType.ASSET)
        );
    }
}
