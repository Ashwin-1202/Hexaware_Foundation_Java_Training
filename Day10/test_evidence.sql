USE retail_pract;
SELECT product_id, sku, cost_price, unit_price FROM products ORDER BY product_id;

-- Single-row valid price update
UPDATE products
SET unit_price = 22.50
WHERE product_id = 1;

-- Multi-row valid price update 
UPDATE products
SET unit_price = ROUND(unit_price * 1.05, 2)
WHERE product_id IN (1, 2);

-- Below-cost rejection 
UPDATE products
SET unit_price = 5.00
WHERE product_id = 1;

SELECT * FROM price_audit ORDER BY audit_id;
SELECT product_id, sku, cost_price, unit_price FROM products ORDER BY product_id;

-- Task 5: List triggers in retail_pract from information_schema
SELECT TRIGGER_NAME, EVENT_MANIPULATION, ACTION_TIMING, EVENT_OBJECT_TABLE
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'retail_pract';