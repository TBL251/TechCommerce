-- V10: Detailed CellphoneS-style grouped technical specifications JSON on products.
-- Uses ANSI/PostgreSQL-compatible SQL for both H2 (MODE=PostgreSQL in tests) and PostgreSQL 16/17 (dev/prod).

ALTER TABLE products
    ADD COLUMN specs_json TEXT NOT NULL DEFAULT '[]';
