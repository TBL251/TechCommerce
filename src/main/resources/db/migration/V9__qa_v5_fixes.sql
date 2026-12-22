-- V9: Ordered variants, voucher conditions, and real product ratings.
-- Compatible with PostgreSQL 16/17 (prod) and H2 MODE=PostgreSQL (test).

ALTER TABLE order_items ADD COLUMN variant_id BIGINT REFERENCES product_variants(id) ON DELETE SET NULL;
ALTER TABLE order_items ADD COLUMN variant_label VARCHAR(130) NOT NULL DEFAULT '';
CREATE INDEX idx_order_items_variant ON order_items(variant_id);

-- NULL means the voucher has no such restriction.
ALTER TABLE vouchers ADD COLUMN payment_method VARCHAR(20);
ALTER TABLE vouchers ADD COLUMN fulfillment_type VARCHAR(20);
ALTER TABLE vouchers ADD COLUMN category_slugs VARCHAR(500);

UPDATE vouchers SET payment_method = 'VNPAY' WHERE UPPER(code) = 'VNPAY5';
UPDATE vouchers SET fulfillment_type = 'PICKUP' WHERE UPPER(code) = 'PICKUP15';
UPDATE vouchers SET category_slugs = 'laptop,man-hinh' WHERE UPPER(code) = 'TECH500K';

UPDATE products SET review_count = 0, rating = '0.0';
UPDATE products
SET review_count = (SELECT COUNT(*) FROM reviews r WHERE r.product_id = products.id),
    rating = (SELECT CAST(CAST(ROUND(AVG(CAST(r.rating AS DECIMAL(10, 4))), 1) AS DECIMAL(3, 1)) AS VARCHAR(10))
              FROM reviews r WHERE r.product_id = products.id)
WHERE EXISTS (SELECT 1 FROM reviews r WHERE r.product_id = products.id);
