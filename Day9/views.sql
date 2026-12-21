CREATE DATABASE retail_pract;
USE retail_pract;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(32) NOT NULL UNIQUE,
    product_name VARCHAR(120) NOT NULL,
    supplier_name VARCHAR(120) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    stock_qty INT NOT NULL CHECK (stock_qty >= 0),
    reorder_level INT NOT NULL DEFAULT 10,
    is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(120) NOT NULL,
    order_status ENUM('PENDING', 'PROCESSING', 'SHIPPED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE order_followups (
    followup_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_followup_order (order_id),
    CONSTRAINT fk_fu_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;

INSERT INTO products (sku, product_name, supplier_name, cost_price, unit_price, stock_qty, reorder_level, is_active) VALUES
    ('SKU-101', 'Wireless Mouse', 'Apex Supply', 8.00, 19.99, 45, 10, 1),
    ('SKU-102', 'Mechanical Keyboard', 'KeyCraft Ltd', 35.00, 79.00, 6, 15, 1),
    ('SKU-103', 'USB-C Hub', 'CableWorks', 12.00, 29.50, 4, 10, 1),
    ('SKU-104', 'Desk Lamp', 'Lumina Co', 14.00, 34.00, 25, 8, 0);

INSERT INTO orders (customer_name, order_status, order_date) VALUES
    ('Acme Retail', 'PENDING', NOW() - INTERVAL 5 DAY),
    ('BrightMart', 'PENDING', NOW() - INTERVAL 4 DAY),
    ('QuickShop', 'PENDING', NOW() - INTERVAL 1 DAY),
    ('MetroGoods', 'SHIPPED', NOW() - INTERVAL 7 DAY);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 2, 19.99),
    (1, 2, 1, 79.00),
    (2, 3, 1, 29.50),
    (3, 1, 1, 19.99),
    (4, 4, 2, 34.00);
CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    o.customer_name,
    o.order_status,
    o.order_date,
    COUNT(oi.order_item_id) AS line_count,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0.00) AS subtotal
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.customer_name, o.order_status, o.order_date;

CREATE VIEW vw_low_stock AS
SELECT
    product_id,
    sku,
    product_name,
    unit_price,
    stock_qty,
    reorder_level
FROM products
WHERE is_active = 1
  AND stock_qty <= reorder_level;

CREATE VIEW vw_active_reorder_products AS
SELECT
    product_id,
    sku,
    product_name,
    stock_qty,
    reorder_level,
    is_active
FROM products
WHERE is_active = 1
WITH CHECK OPTION;

SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;

-- Allowed update (stays within is_active = 1)
UPDATE vw_active_reorder_products
SET reorder_level = 12
WHERE product_id = 1;

-- Rejected by WITH CHECK OPTION (would violate is_active = 1)
UPDATE vw_active_reorder_products
SET is_active = 0
WHERE product_id = 1;
