package com.finguard.financial.enums.model;

import com.finguard.financial.enums.EntryType;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class journalEntry {

    private final String id;
    private final String transactionId;
    private final String description;
    private final LocalDateTime createdAt;
    private final List<journalLine> lines;

    private boolean posted;

    public journalEntry(
            String id,
            String transactionId,
            String description) {

        if (id == null || id.isBlank()) {
            throw new IllegalArgumentException("Entry ID cannot be empty");
        }

        if (description == null || description.isBlank()) {
            throw new IllegalArgumentException("Description cannot be empty");
        }

        this.id = id;
        this.transactionId = transactionId;
        this.description = description;
        this.createdAt = LocalDateTime.now();
        this.lines = new ArrayList<>();
        this.posted = false;
    }

    public void addline(journalLine line) {
        if (posted) {
            throw new IllegalStateException("Posted entries cannot be modified");
        }

        if (line == null) {
            throw new IllegalArgumentException("Journal line cannot be null");
        }

        lines.add(line);
    }

    public void post(){
        if (posted) {
            throw new IllegalStateException("Entry already posted");
        }

        if (lines.size() < 2) {
            throw new IllegalStateException("An entry requires at least two lines");
        }

        BigDecimal debits = calculateTotal(EntryType.DEBIT);
        BigDecimal credits = calculateTotal(EntryType.CREDIT);

        if (debits.compareTo(credits) != 0) {
            throw new IllegalStateException("Debits and credits must balance");
        }

        posted = true;
    }

    private BigDecimal calculateTotal(EntryType type){
        return lines.stream()
        .filter(line -> line.getType() == type)
        .map(journalLine::getAmount)
        .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    public String getId(){
        return id;
    }

    public String getTransactionId(){
        return transactionId;
    }

    public String getDescription(){
        return description;
    }
    
    public LocalDateTime getCreatedAt(){
        return createdAt;
    }

    public List<journalLine> getLines(){
        return 
        Collections.unmodifiableList(lines);
    }

    public boolean isPosted(){
        return posted;
    }
}