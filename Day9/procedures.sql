USE retail_pract;

DELIMITER //

DROP FUNCTION IF EXISTS fn_order_total_with_tax //
CREATE FUNCTION fn_order_total_with_tax(
    p_order_id INT,
    p_tax_rate DECIMAL(5,4)
) RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_subtotal DECIMAL(12,2);

    SELECT COALESCE(SUM(quantity * unit_price), 0.00)
    INTO v_subtotal
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN ROUND(v_subtotal * (1 + p_tax_rate), 2);
END //

DROP PROCEDURE IF EXISTS sp_place_order //
CREATE PROCEDURE sp_place_order(
    IN p_customer_name VARCHAR(120),
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_order_id INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_active TINYINT(1);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    START TRANSACTION;

    SELECT stock_qty, unit_price, is_active
    INTO v_stock, v_price, v_active
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF v_active IS NULL OR v_active = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Product not found or inactive';
    END IF;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock for order fulfilment';
    END IF;

    INSERT INTO orders (customer_name, order_status)
    VALUES (p_customer_name, 'PENDING');

    SET p_order_id = LAST_INSERT_ID();

    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (p_order_id, p_product_id, p_quantity, v_price);

    UPDATE products
    SET stock_qty = stock_qty - p_quantity
    WHERE product_id = p_product_id;

    COMMIT;
END //

DELIMITER ;

-- Task 2: Valid order placement
SET @new_order_id = 0;
CALL sp_place_order('Northwind Supply', 1, 3, @new_order_id);
SELECT @new_order_id AS placed_order_id;

-- Task 3: Function inside SELECT
SELECT
    order_id,
    customer_name,
    fn_order_total_with_tax(order_id, 0.18) AS total_with_18pct_tax
FROM orders
ORDER BY order_id;

-- Task 5: Business error via SIGNAL SQLSTATE '45000' (caller sees Error 1644)
SET @failed_order_id = 0;
CALL sp_place_order('BadOrder Co', 3, 9999, @failed_order_id);