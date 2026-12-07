-- V5: Additive checkout idempotency key and catalog/order lookup indexes
-- Compatible with both PostgreSQL 16 (production) and H2 (test profile)

ALTER TABLE orders
    ADD COLUMN idempotency_key VARCHAR(100);

CREATE UNIQUE INDEX uq_orders_idempotency_key ON orders(idempotency_key);
CREATE INDEX idx_orders_store_created ON orders(store_id, created_at);
CREATE INDEX idx_products_active_featured ON products(active, featured);
