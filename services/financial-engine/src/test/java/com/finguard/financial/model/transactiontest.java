
package com.finguard.financial.model;

import com.finguard.financial.enums.TransactionStatus;
import com.finguard.financial.enums.model.transaction;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

class TransactionTest {

    @Test
    void shouldCreateTransaction() {
        transaction transaction = new transaction(
                "TRX-001",
                "CUS-001",
                new BigDecimal("100.00"),
                "BRL"
        );

        assertEquals(TransactionStatus.PENDING, transaction.getStatus());
        assertEquals(0, transaction.getAmount().compareTo(new BigDecimal("100.00")));
    }

    @Test
    void shouldRejectNegativeAmount() {
        assertThrows(
                IllegalArgumentException.class,
                () -> new transaction(
                        "TRX-001",
                        "CUS-001",
                        new BigDecimal("-100.00"),
                        "BRL"
                )
        );
    }

    @Test
    void shouldSettleApprovedTransaction() {
        transaction transaction = new transaction(
                "TRX-001",
                "CUS-001",
                new BigDecimal("100.00"),
                "BRL"
        );

        transaction.approve();
        transaction.settled();

        assertEquals(TransactionStatus.SETTLED, transaction.getStatus());
        assertNotNull(transaction.getSettledAt());
    }

    @Test
    void shouldNotSettlePendingTransaction() {
        transaction transaction = new transaction(
                "TRX-001",
                "CUS-001",
                new BigDecimal("100.00"),
                "BRL"
        );

        assertThrows(IllegalStateException.class, transaction::settled);
    }
}
