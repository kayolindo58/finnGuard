package com.finguard.financial.enums.model;

import com.finguard.financial.enums.EntryType;

import java.math.BigDecimal;
import java.util.Objects;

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

        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Amount must be positive");
        }

        this.id = id;
        this.account = Objects.requireNonNull(account);
        this.type = Objects.requireNonNull(type);
        this.amount = amount;

        if (!account.isActive()) {
            throw new IllegalArgumentException("Account must be active");
        }

    }

    public String getId(){
        return id;
    }

    public Account getAccount(){
        return account;
    }

    public EntryType getType(){
        return type;
    }

    public BigDecimal getAmount(){
        return amount;
    }
}