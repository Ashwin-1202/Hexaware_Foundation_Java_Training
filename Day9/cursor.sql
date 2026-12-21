USE retail_pract;

DELIMITER //
DROP PROCEDURE IF EXISTS sp_followup_stale_orders_cursor //
CREATE PROCEDURE sp_followup_stale_orders_cursor(IN p_days INT)
BEGIN
    DECLARE v_done TINYINT DEFAULT 0;
    DECLARE v_order_id INT;

    DECLARE cur_stale_orders CURSOR FOR
        SELECT o.order_id
        FROM orders o
        LEFT JOIN order_followups f ON f.order_id = o.order_id
        WHERE o.order_status = 'PENDING'
          AND o.order_date < (NOW() - INTERVAL p_days DAY)
          AND f.order_id IS NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_stale_orders;
    read_loop: LOOP
        FETCH cur_stale_orders INTO v_order_id;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO order_followups (order_id, reason)
        VALUES (v_order_id, CONCAT('Pending more than ', p_days, ' days'));
    END LOOP;
    CLOSE cur_stale_orders;
END //
DELIMITER ;

CALL sp_followup_stale_orders_cursor(3);
SELECT * FROM order_followups ORDER BY order_id;

-- Set-based equivalent
INSERT INTO order_followups (order_id, reason)
SELECT
    o.order_id,
    'Pending more than 3 days (set-based)'
FROM orders o
LEFT JOIN order_followups f ON f.order_id = o.order_id
WHERE o.order_status = 'PENDING'
  AND o.order_date < (NOW() - INTERVAL 3 DAY)
  AND f.order_id IS NULL;