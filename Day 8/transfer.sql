CREATE DATABASE bank_lab;
USE bank_lab;
CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    status ENUM('ACTIVE', 'FROZEN', 'CLOSED') NOT NULL DEFAULT 'ACTIVE',
    balance DECIMAL(12,2) NOT NULL CHECK (balance >= 0)
) ENGINE=InnoDB;

CREATE TABLE transactions_log (
    txn_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    txn_type ENUM('DEBIT', 'CREDIT', 'FEE') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    balance_after DECIMAL(12,2) NOT NULL,
    txn_time DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT fk_txn_account FOREIGN KEY (account_id) REFERENCES accounts(account_id)
) ENGINE=InnoDB;

INSERT INTO accounts (account_id, account_holder, status, balance) VALUES
    (101, 'Alice', 'ACTIVE', 5000.00),
    (102, 'Bob', 'ACTIVE', 1500.00),
    (103, 'Charlie', 'FROZEN', 2000.00);

-- Task 1: Validated Funds Transfer (COMMIT)
DELIMITER //
CREATE PROCEDURE sp_transfer_funds(
    IN p_from_acct INT,
    IN p_to_acct INT,
    IN p_amount DECIMAL(12,2),
    IN p_fee DECIMAL(12,2),
    IN p_force_fail BOOLEAN
)
BEGIN
    DECLARE v_from_status VARCHAR(16);
    DECLARE v_to_status VARCHAR(16);
    DECLARE v_from_bal DECIMAL(12,2);
    DECLARE v_to_bal DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status, balance INTO v_from_status, v_from_bal
    FROM accounts WHERE account_id = p_from_acct FOR UPDATE;

    SELECT status, balance INTO v_to_status, v_to_bal
    FROM accounts WHERE account_id = p_to_acct FOR UPDATE;

    IF v_from_status IS NULL OR v_to_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account not found';
    END IF;

    IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account is not ACTIVE';
    END IF;

    IF p_amount <= 0 OR v_from_bal < (p_amount + p_fee) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient funds or invalid amount';
    END IF;

    -- Debit sender
    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from_acct;

    INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
    SELECT account_id, 'DEBIT', p_amount, balance
    FROM accounts WHERE account_id = p_from_acct;

    -- Credit receiver
    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to_acct;

    INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
    SELECT account_id, 'CREDIT', p_amount, balance
    FROM accounts WHERE account_id = p_to_acct;

    -- Task 3: Savepoint before fee posting
    SAVEPOINT sp_after_transfer;

    IF p_fee > 0 THEN
        UPDATE accounts
        SET balance = balance - p_fee
        WHERE account_id = p_from_acct;

        INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
        SELECT account_id, 'FEE', p_fee, balance
        FROM accounts WHERE account_id = p_from_acct;
    END IF;

    -- Task 2 hook: deliberate failure after debit
    IF p_force_fail THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Simulated post-debit failure';
    END IF;

    COMMIT;
END //
DELIMITER ;

-- Run valid transfer with fee (COMMIT)
CALL sp_transfer_funds(101, 102, 500.00, 15.00, FALSE);
SELECT account_id, status, balance FROM accounts ORDER BY account_id;

-- Task 2: Deliberate Failure After Debit

SELECT account_id, balance AS bal_before_failed_txn FROM accounts WHERE account_id IN (101, 102);

START TRANSACTION;
UPDATE accounts SET balance = balance - 300.00 WHERE account_id = 101;
INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
SELECT account_id, 'DEBIT', 300.00, balance FROM accounts WHERE account_id = 101;

-- Unchecked/unhandled simulated failure inside manual block
SELECT balance AS bal_mid_txn_before_rollback FROM accounts WHERE account_id = 101;
ROLLBACK;

SELECT account_id, balance AS bal_after_rollback FROM accounts WHERE account_id IN (101, 102);
SELECT * FROM transactions_log ORDER BY txn_id;

-- Task 3: SAVEPOINT & ROLLBACK TO SAVEPOINT
START TRANSACTION;

UPDATE accounts SET balance = balance - 200.00 WHERE account_id = 101;
INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
SELECT account_id, 'DEBIT', 200.00, balance FROM accounts WHERE account_id = 101;

UPDATE accounts SET balance = balance + 200.00 WHERE account_id = 102;
INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
SELECT account_id, 'CREDIT', 200.00, balance FROM accounts WHERE account_id = 102;

SAVEPOINT sp_fee;

UPDATE accounts SET balance = balance - 25.00 WHERE account_id = 101;
INSERT INTO transactions_log (account_id, txn_type, amount, balance_after)
SELECT account_id, 'FEE', 25.00, balance FROM accounts WHERE account_id = 101;

-- Undo only the fee step;
ROLLBACK TO SAVEPOINT sp_fee;
RELEASE SAVEPOINT sp_fee;

COMMIT;

SELECT account_id, balance AS final_balances_after_savepoint_commit
FROM accounts
WHERE account_id IN (101, 102);

SELECT * FROM accounts;
