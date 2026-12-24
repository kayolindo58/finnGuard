
package com.finguard.financial.model;

import com.finguard.financial.enums.AccountType;
import com.finguard.financial.enums.EntryType;
import com.finguard.financial.enums.model.Account;
import com.finguard.financial.enums.model.journalLine;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

class JournalLineTest {

    @Test
    void shouldCreateDebitLine() {
        Account account = new Account("ACC-001", "Cash", AccountType.ASSET);

        journalLine line = new journalLine(
                "LIN-001",
                account,
                EntryType.DEBIT,
                new BigDecimal("100.00")
        );

        assertEquals(EntryType.DEBIT, line.getType());
        assertEquals(0, line.getAmount().compareTo(new BigDecimal("100.00")));
    }

    @Test
    void shouldRejectInactiveAccount() {
        Account account = new Account("ACC-001", "Cash", AccountType.ASSET);
        account.deactive();

        assertThrows(
                IllegalArgumentException.class,
                () -> new journalLine(
                        "LIN-001",
                        account,
                        EntryType.DEBIT,
                        new BigDecimal("100.00")
                )
        );
    }
}
