
package com.finguard.financial.model;

import com.finguard.financial.enums.AccountType;
import com.finguard.financial.enums.EntryType;
import com.finguard.financial.enums.model.Account;
import com.finguard.financial.enums.model.journalEntry;
import com.finguard.financial.enums.model.journalLine;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

class JournalEntryTest {

    @Test
    void shouldPostBalancedEntry() {
        Account cash = new Account("ACC-001", "Cash", AccountType.ASSET);
        Account liability = new Account("ACC-002", "Liability", AccountType.LIABILITY);

        journalEntry entry = new journalEntry("JRN-001", "TRX-001", "Test");

        entry.addline(new journalLine(
                "LIN-001", cash, EntryType.DEBIT, new BigDecimal("100.00")
        ));

        entry.addline(new journalLine(
                "LIN-002", liability, EntryType.CREDIT, new BigDecimal("100.00")
        ));

        entry.post();

        assertTrue(entry.isPosted());
    }

    @Test
    void shouldRejectUnbalancedEntry() {
        Account cash = new Account("ACC-001", "Cash", AccountType.ASSET);
        Account liability = new Account("ACC-002", "Liability", AccountType.LIABILITY);

        journalEntry entry = new journalEntry("JRN-001", "TRX-001", "Test");

        entry.addline(new journalLine(
                "LIN-001", cash, EntryType.DEBIT, new BigDecimal("100.00")
        ));

        entry.addline(new journalLine(
                "LIN-002", liability, EntryType.CREDIT, new BigDecimal("80.00")
        ));

        assertThrows(IllegalStateException.class, entry::post);
    }

    @Test
    void shouldNotModifyPostedEntry() {
        Account cash = new Account("ACC-001", "Cash", AccountType.ASSET);
        Account liability = new Account("ACC-002", "Liability", AccountType.LIABILITY);

        journalEntry entry = new journalEntry("JRN-001", "TRX-001", "Test");

        entry.addline(new journalLine(
                "LIN-001", cash, EntryType.DEBIT, new BigDecimal("100.00")
        ));

        entry.addline(new journalLine(
                "LIN-002", liability, EntryType.CREDIT, new BigDecimal("100.00")
        ));

        entry.post();

        assertThrows(
                IllegalStateException.class,
                () -> entry.addline(new journalLine(
                        "LIN-003", cash, EntryType.DEBIT, new BigDecimal("10.00")
                ))
        );
    }
}
