package com.finguard.service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import com.finguard.financial.enums.model.journalEntry;

public class ladgerservice{
    private final List<journalEntry> entries = new ArrayList<>();

    public void postEntry(journalEntry entry){
        if (entry == null){
            throw new IllegalArgumentException("Journal entry cannot be null");
        }

        if (entry.isPosted()){
            throw new IllegalStateException(
                "Entry is already posted"
            );
        }

        entry.post();
        entries.add(entry);
    }

    public List<journalEntry> getEntries(){
        return Collections.unmodifiableList(entries);
    }

    public journalEntry findById(String id){
        return entries.stream().filter(entry -> entry.getId().equals(id)).findFirst().orElseThrow(() -> new IllegalArgumentException("Journal entry not found"));
    }

      public List<journalEntry> findByTransactionId(String transactionId){
               return entries.stream().filter(entry ->
              entry.getTransactionId().equals(transactionId)
              ).toList();
         }

         public int getTotalEntries(){
            return entries.size();
         }
    }