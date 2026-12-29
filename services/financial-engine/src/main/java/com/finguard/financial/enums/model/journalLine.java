package com.finguard.financial.enums.model;

import java.math.BigDecimal;
import java.util.Objects;

import com.finguard.financial.enums.EntryType;

public class journalLine {

    private final String id;
    private final Account account;
    private final EntryType type;
    private final BigDecimal amount;

    public journalLine(
            String id,
            Account account,
            EntryType type,
            BigDecimal amount) {

        if (id == null || id.isBlank()) {
            throw new IllegalArgumentException("Account ID cannot be empty");
        }

        this.id = id;
        this.account = Objects.requireNonNull(account, "Account cannot be null");
        this.type = Objects.requireNonNull(type, "Entry type cannot be null");
        this.amount = amount;

        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0){
            throw new IllegalArgumentException("Amount must be positive");
        }

        if (!account.isActive()) {
            throw new IllegalArgumentException("Account must be active");
        }

    }

    public String getId() {
        return id;
    }

    public Account getAccount() {
        return account;
    }

    public EntryType getType() {
        return type;
    }

    public BigDecimal getAmount() {
        return amount;
    }
}
