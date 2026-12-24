package com.finguard.financial;

import java.math.BigDecimal;

import com.finguard.financial.enums.AccountType;
import com.finguard.financial.enums.EntryType;
import com.finguard.financial.enums.model.Account;
import com.finguard.financial.enums.model.journalEntry;
import com.finguard.financial.enums.model.journalLine;
import com.finguard.financial.enums.model.transaction;

public class main {

    public static void Main(String[] args) {
        Account cash = new Account(
                "ACC-001",
                "Cash",
                AccountType.ASSET);

        Account payable = new Account(
                "ACC-002",
                "Payment Liability",
                AccountType.LIABILITY);

        transaction transaction = new transaction(
                "TRX-001",
                "CUS-001",
                new BigDecimal("250.00"),
                "BRL");

        transaction.approve();
        transaction.settled();

        journalEntry entry = new journalEntry(
                "JRN-001",
                transaction.getId(),
                "Payment settlement");

        entry.addline(new journalLine(
                "LIN-001",
                cash,
                EntryType.DEBIT,
                new BigDecimal("250.00")));

        entry.addline(new journalLine(
                "LIN-002",
                payable,
                EntryType.CREDIT,
                new BigDecimal("250.00")));

        entry.post();

        System.out.println("Transaction: " + transaction.getStatus());
        System.out.println("Journal entry posted: " + entry.isPosted());
        System.out.println("Lines: " + entry.getLines().size());
    }
}

// chorei de felicidade, 2h e 30 min em account, transaction, journalline, journalentry e main
// agora sofrer na parte de teste