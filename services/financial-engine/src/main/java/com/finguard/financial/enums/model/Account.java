package com.finguard.financial.enums.model;

import com.finguard.financial.enums.AccountType;

import java.util.Objects;

public class Account {

    private final String id;
    private String name;
    private final AccountType type;
    private boolean active;

    public Account(String id, String name, AccountType type) {
        if (id == null || id.isBlank()) {
            throw new IllegalArgumentException("Account ID cannot be empty");
        }

        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("Account NAME cannot be empty");
        }

        this.id = id;
        this.name = name;
        this.type = Objects.requireNonNull(type, "Account type cannot be null");
        this.active = true;

    }

    public String getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public AccountType getType() {
        return type;
    }

    public boolean isActive() {
        return active;
    }

    public void rename(String name) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("Account NAME cannot be empty");
        }

        this.name = name;
    }

    public void deactive() {
        this.active = false;
    }
}