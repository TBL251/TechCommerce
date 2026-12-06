-- V4: Non-destructive security and commerce consistency columns
-- Compatible with both PostgreSQL 16 (production) and H2 (test profile)

ALTER TABLE users
    ADD COLUMN token_version INT NOT NULL DEFAULT 0;

ALTER TABLE orders
    ADD COLUMN stock_restored BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE orders
    ADD COLUMN payment_txn_ref VARCHAR(80);
