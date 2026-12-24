package com.finguard.financial.enums.model;

import com.finguard.financial.enums.TransactionStatus;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Objects;

public class transaction {

    private final String id;
    private final String customerId;
    private final BigDecimal amount;
    private final String currency;
    private TransactionStatus status;
    private final LocalDateTime createdAt;
    private LocalDateTime settledAt;

    public transaction(String id, String customerId,
            BigDecimal amount, String currency) {

        if (id == null || id.isBlank()) {
            throw new IllegalArgumentException("Account ID cannot be empty");
        }

        if (customerId == null || customerId.isBlank()) {
            throw new IllegalArgumentException("Custmer ID cannot be empty");
        }

        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Amount must be positive");
        }

        if (currency == null || !currency.matches("[A-Z]{3}")) {
            throw new IllegalArgumentException("Invalid currency");
        }

        this.id = id;
        this.customerId = customerId;
        this.amount = amount;
        this.currency = currency;
        this.status = TransactionStatus.PENDING;
        this.createdAt = LocalDateTime.now();
    }

    public String getId(){
        return id;
    }

    public String getcustomerId(){
        return customerId;
    }

    public BigDecimal getAmount(){
        return amount;
    }

    public String getCurrency(){
        return currency;
    }

    public TransactionStatus getStatus(){
        return status;
    }

    public LocalDateTime getCreatedAt(){
        return createdAt;
    }

    public LocalDateTime getSettledAt(){
        return settledAt;
    }

    public void approve(){
        if (status != TransactionStatus.PENDING) {
            throw new IllegalStateException("Only pending transactions can be approved");
        }

        this.status = TransactionStatus.APPROVED;
    }

    public void rejected(){
        if (status != TransactionStatus.PENDING) {
            throw new IllegalStateException("Only pending transactions can be rejected");
        }

        this.status = TransactionStatus.REJECTED;
    }

    public void settled(){
        if (status != TransactionStatus.APPROVED) {
            throw new IllegalStateException("Only approved transactions can be settled");
        }

        status = TransactionStatus.SETTLED;
        settledAt = LocalDateTime.now();
    }
}