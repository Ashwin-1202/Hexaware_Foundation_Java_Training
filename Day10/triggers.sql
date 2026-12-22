USE retail_pract;
CREATE TABLE price_audit (
    audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    changed_by VARCHAR(128) NOT NULL,
    changed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT fk_audit_product FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER trg_products_price_audit_au
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NOT (OLD.unit_price <=> NEW.unit_price) THEN
        INSERT INTO price_audit (product_id, old_price, new_price, changed_by, changed_at)
        VALUES (OLD.product_id, OLD.unit_price, NEW.unit_price, CURRENT_USER(), NOW(6));
    END IF;
END //
DELIMITER ;
DELIMITER //
CREATE TRIGGER trg_products_price_floor_bu
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.unit_price < NEW.cost_price THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'unit_price cannot be lower than cost_price';
    END IF;
END //
DELIMITER ;
