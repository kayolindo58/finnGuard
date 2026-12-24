-- ============================================================
-- FinGuard (finnGuard) - schema inicial do banco de dados
-- SGBD: MySQL 8.x / MariaDB 10.5+ (InnoDB, utf8mb4)
--
-- Executa em qualquer cliente SQL: nao usa DELIMITER, BEGIN...END,
-- variaveis nem handlers. Cada trigger tem corpo de uma unica instrucao.
--
-- Como aplicar:
--   mysql -u root -p < database/migrations/001_create_schema.sql
-- ou abra este arquivo no MySQL Workbench / phpMyAdmin e execute tudo.
-- ============================================================

CREATE DATABASE IF NOT EXISTS fingurad
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE fingurad;

DROP TABLE IF EXISTS journal_lines;
DROP TABLE IF EXISTS journal_entries;
DROP TABLE IF EXISTS fraud_assessments;
DROP TABLE IF EXISTS credit_assessments;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS credit_applications;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS roles;

-- ------------------------------------------------------------
-- roles: cargos e permissoes de acesso ao sistema
-- ------------------------------------------------------------
CREATE TABLE roles (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(50)  NOT NULL,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_roles_name UNIQUE (name)
) ENGINE = InnoDB COMMENT = 'Cargos e permissoes de acesso';

-- ------------------------------------------------------------
-- users: usuarios internos que acessam o sistema
-- password_hash guarda apenas o hash (bcrypt/Argon2), nunca a senha
-- ------------------------------------------------------------
CREATE TABLE users (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name          VARCHAR(150) NOT NULL,
  email         VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255) NOT NULL COMMENT 'Hash da senha (bcrypt/Argon2), nunca a senha original',
  role_id       BIGINT UNSIGNED NOT NULL,
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id)
    REFERENCES roles (id) ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE = InnoDB COMMENT = 'Usuarios internos do sistema';

-- ------------------------------------------------------------
-- customers: clientes analisados pelo FinGuard
-- ------------------------------------------------------------
CREATE TABLE customers (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name  VARCHAR(150) NOT NULL,
  email      VARCHAR(255) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_customers_email UNIQUE (email)
) ENGINE = InnoDB COMMENT = 'Clientes analisados pelo FinGuard';

-- ------------------------------------------------------------
-- credit_applications: solicitacoes de credito dos clientes
-- ------------------------------------------------------------
CREATE TABLE credit_applications (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id      BIGINT UNSIGNED NOT NULL,
  requested_amount DECIMAL(15,2) NOT NULL,
  status           ENUM('pending','under_review','approved','rejected','cancelled')
                   NOT NULL DEFAULT 'pending',
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT chk_credit_requested_amount CHECK (requested_amount > 0),
  CONSTRAINT fk_credit_customer FOREIGN KEY (customer_id)
    REFERENCES customers (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_credit_customer (customer_id),
  INDEX idx_credit_status (status)
) ENGINE = InnoDB COMMENT = 'Solicitacoes de credito dos clientes';

-- ------------------------------------------------------------
-- credit_assessments: avaliacoes de risco de credito
-- model_version e obrigatorio: rastreia qual modelo gerou o escore
-- ------------------------------------------------------------
CREATE TABLE credit_assessments (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  application_id BIGINT UNSIGNED NOT NULL,
  model_version  VARCHAR(30) NOT NULL,
  risk_score     DECIMAL(5,2) NOT NULL COMMENT 'Escala de 0 a 100',
  decision       ENUM('approved','rejected','manual_review') NOT NULL,
  assessed_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT chk_credit_risk_score CHECK (risk_score BETWEEN 0 AND 100),
  CONSTRAINT fk_credit_assessment_application FOREIGN KEY (application_id)
    REFERENCES credit_applications (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_credit_assessment_application (application_id)
) ENGINE = InnoDB COMMENT = 'Avaliacoes de risco de credito';

-- ------------------------------------------------------------
-- transactions: transacoes financeiras dos clientes
-- settled_at e controlado por trigger; NULL enquanto nao liquidada
-- ------------------------------------------------------------
CREATE TABLE transactions (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id  BIGINT UNSIGNED NOT NULL,
  amount       DECIMAL(15,2) NOT NULL,
  currency     CHAR(3) NOT NULL DEFAULT 'BRL',
  status       ENUM('pending','settled','failed','cancelled')
               NOT NULL DEFAULT 'pending',
  settled_at   DATETIME NULL COMMENT 'Momento da liquidacao; NULL enquanto nao liquidada',
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT chk_transaction_amount CHECK (amount > 0),
  CONSTRAINT chk_transaction_currency CHECK (CHAR_LENGTH(currency) = 3),
  CONSTRAINT fk_transaction_customer FOREIGN KEY (customer_id)
    REFERENCES customers (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_transaction_customer (customer_id),
  INDEX idx_transaction_status (status)
) ENGINE = InnoDB COMMENT = 'Transacoes financeiras dos clientes';

-- ------------------------------------------------------------
-- fraud_assessments: avaliacoes antifraude das transacoes
-- ------------------------------------------------------------
CREATE TABLE fraud_assessments (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  transaction_id BIGINT UNSIGNED NOT NULL,
  model_version  VARCHAR(30) NOT NULL,
  fraud_score    DECIMAL(5,2) NOT NULL COMMENT 'Escala de 0 a 100',
  decision       ENUM('legitimate','fraudulent','manual_review') NOT NULL,
  assessed_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT chk_fraud_score CHECK (fraud_score BETWEEN 0 AND 100),
  CONSTRAINT fk_fraud_transaction FOREIGN KEY (transaction_id)
    REFERENCES transactions (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_fraud_transaction (transaction_id)
) ENGINE = InnoDB COMMENT = 'Avaliacoes antifraude das transacoes';

-- ------------------------------------------------------------
-- accounts: contas financeiras internas vinculadas ao cliente
-- Nao guarda saldo: o saldo e derivado da soma das journal_lines
-- ------------------------------------------------------------
CREATE TABLE accounts (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id  BIGINT UNSIGNED NOT NULL,
  account_type VARCHAR(50) NOT NULL COMMENT 'Ex.: checking, savings, receivable, payable, asset, liability, equity, revenue, expense',
  status       ENUM('active','blocked','closed') NOT NULL DEFAULT 'active',
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_account_customer FOREIGN KEY (customer_id)
    REFERENCES customers (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_account_customer (customer_id)
) ENGINE = InnoDB COMMENT = 'Contas financeiras internas vinculadas ao cliente';

-- ------------------------------------------------------------
-- journal_entries: lancamentos contabeis
-- transaction_id UNIQUE => no maximo 1 lancamento por transacao
-- reverses_entry_id => estorno de um lancamento confirmado
-- status: draft -> posted; posted e imutavel (corrige por estorno)
-- ------------------------------------------------------------
CREATE TABLE journal_entries (
  id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  transaction_id     BIGINT UNSIGNED NULL COMMENT 'NULL apenas em lancamentos de estorno',
  reverses_entry_id  BIGINT UNSIGNED NULL COMMENT 'Lancamento original estornado por este',
  description        VARCHAR(255) NOT NULL,
  status             ENUM('draft','posted') NOT NULL DEFAULT 'draft',
  created_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_journal_transaction UNIQUE (transaction_id),
  CONSTRAINT uq_journal_reversal UNIQUE (reverses_entry_id),
  CONSTRAINT fk_journal_transaction FOREIGN KEY (transaction_id)
    REFERENCES transactions (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_journal_reversal FOREIGN KEY (reverses_entry_id)
    REFERENCES journal_entries (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_journal_status (status)
) ENGINE = InnoDB COMMENT = 'Lancamentos contabeis gerados por transacoes liquidadas';

-- ------------------------------------------------------------
-- journal_lines: debitos e creditos de cada lancamento
-- ------------------------------------------------------------
CREATE TABLE journal_lines (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  journal_entry_id BIGINT UNSIGNED NOT NULL,
  account_id       BIGINT UNSIGNED NOT NULL,
  entry_type       ENUM('debit','credit') NOT NULL,
  amount           DECIMAL(15,2) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT chk_journal_line_amount CHECK (amount > 0),
  CONSTRAINT fk_journal_line_entry FOREIGN KEY (journal_entry_id)
    REFERENCES journal_entries (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_journal_line_account FOREIGN KEY (account_id)
    REFERENCES accounts (id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  INDEX idx_journal_line_entry (journal_entry_id),
  INDEX idx_journal_line_account (account_id)
) ENGINE = InnoDB COMMENT = 'Linhas de debito/credito de um lancamento contabil';

-- ============================================================
-- TRIGGERS DE INTEGRIDADE
--
-- Cada trigger tem corpo de UMA unica instrucao (sem BEGIN...END
-- e sem DELIMITER). Para abortar condicionalmente usa-se
-- CASE + UPDATEXML; o argumento depende de OLD/NEW para nao ser
-- dobrado como constante pelo otimizador. A mensagem aparece como
-- "XPATH syntax error: '<mensagem>'".
-- ============================================================

-- Ao inserir transacao ja liquidada, carimba settled_at
CREATE TRIGGER trg_transactions_bi_settled_at
BEFORE INSERT ON transactions FOR EACH ROW
SET NEW.settled_at = CASE
  WHEN NEW.status = 'settled' THEN COALESCE(NEW.settled_at, NOW())
  ELSE NULL
END;

-- Transacao liquidada e imutavel: nao pode ser liquidada de novo
-- nem voltar para outro estado (regras 4 e 5)
CREATE TRIGGER trg_transactions_bu_settlement
BEFORE UPDATE ON transactions FOR EACH ROW
SET NEW.settled_at = CASE
  WHEN OLD.status = 'settled' THEN
    UPDATEXML(1, CONCAT('x Transacao liquidada e imutavel ', OLD.id), 1)
  WHEN NEW.status = 'settled' THEN NOW()
  ELSE NULL
END;

-- Lancamento nasce draft; so transacao settled pode gerar lancamento (regras 5 e 6)
CREATE TRIGGER trg_journal_entries_bi_insert
BEFORE INSERT ON journal_entries FOR EACH ROW
SET NEW.status = CASE
  WHEN NEW.status = 'posted' THEN
    UPDATEXML(1, CONCAT('x Lancamento deve nascer draft ', COALESCE(NEW.id, 0)), 1)
  WHEN NEW.transaction_id IS NOT NULL
       AND COALESCE((SELECT t.status FROM transactions t WHERE t.id = NEW.transaction_id), 'missing') <> 'settled' THEN
    UPDATEXML(1, CONCAT('x Exige transacao settled ', NEW.transaction_id), 1)
  ELSE NEW.status
END;

-- Lancamento posted e imutavel (regra 7); so transacao settled (regra 5);
-- para confirmar (draft -> posted), debitos e creditos devem fechar > 0 (regra 6)
CREATE TRIGGER trg_journal_entries_bu_update
BEFORE UPDATE ON journal_entries FOR EACH ROW
SET NEW.status = CASE
  WHEN OLD.status = 'posted' THEN
    UPDATEXML(1, CONCAT('x Contabil confirmado e imutavel ', OLD.id), 1)
  WHEN NEW.transaction_id IS NOT NULL
       AND COALESCE((SELECT t.status FROM transactions t WHERE t.id = NEW.transaction_id), 'missing') <> 'settled' THEN
    UPDATEXML(1, CONCAT('x Exige transacao settled ', NEW.transaction_id), 1)
  WHEN NEW.status = 'posted'
       AND (
         (SELECT COUNT(*) FROM journal_lines l WHERE l.journal_entry_id = OLD.id) = 0
         OR (SELECT COALESCE(SUM(CASE WHEN l.entry_type = 'debit' THEN l.amount ELSE 0 END), 0)
               FROM journal_lines l WHERE l.journal_entry_id = OLD.id)
            <> (SELECT COALESCE(SUM(CASE WHEN l.entry_type = 'credit' THEN l.amount ELSE 0 END), 0)
               FROM journal_lines l WHERE l.journal_entry_id = OLD.id)
       ) THEN
    UPDATEXML(1, CONCAT('x Debito e credito nao fecham ', OLD.id), 1)
  ELSE NEW.status
END;

-- Lancamento confirmado nao pode ser apagado (regra 7)
CREATE TRIGGER trg_journal_entries_bd_delete
BEFORE DELETE ON journal_entries FOR EACH ROW
DO CASE
  WHEN OLD.status = 'posted' THEN
    UPDATEXML(1, CONCAT('x Contabil confirmado nao se apaga', OLD.id), 1)
  ELSE 0
END;

-- Lancamento confirmado nao aceita novas linhas (regra 7)
CREATE TRIGGER trg_journal_lines_bi_insert
BEFORE INSERT ON journal_lines FOR EACH ROW
SET NEW.entry_type = CASE
  WHEN COALESCE((SELECT e.status FROM journal_entries e WHERE e.id = NEW.journal_entry_id), 'missing') = 'posted' THEN
    UPDATEXML(1, CONCAT('x Confirmado nao aceita linhas ', NEW.journal_entry_id), 1)
  ELSE NEW.entry_type
END;

-- Linhas de lancamento confirmado nao podem ser alteradas (regra 7)
CREATE TRIGGER trg_journal_lines_bu_update
BEFORE UPDATE ON journal_lines FOR EACH ROW
SET NEW.entry_type = CASE
  WHEN COALESCE((SELECT e.status FROM journal_entries e WHERE e.id = OLD.journal_entry_id), 'missing') = 'posted'
    OR COALESCE((SELECT e.status FROM journal_entries e WHERE e.id = NEW.journal_entry_id), 'missing') = 'posted' THEN
    UPDATEXML(1, CONCAT('x Linha confirmada e imutavel ', OLD.id), 1)
  ELSE NEW.entry_type
END;

-- Linhas de lancamento confirmado nao podem ser apagadas (regra 7)
CREATE TRIGGER trg_journal_lines_bd_delete
BEFORE DELETE ON journal_lines FOR EACH ROW
DO CASE
  WHEN COALESCE((SELECT e.status FROM journal_entries e WHERE e.id = OLD.journal_entry_id), 'missing') = 'posted' THEN
    UPDATEXML(1, CONCAT('x Linha confirmada nao se apaga ', OLD.id), 1)
  ELSE 0
END;
