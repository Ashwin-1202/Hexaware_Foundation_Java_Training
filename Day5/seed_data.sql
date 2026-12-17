-- Day 5 Assignment Set-2 
-- Done by Ashwin V
USE bank_branch_db;
INSERT INTO test(info) VALUES ('a'), ('b'), ('c');
START TRANSACTION;
DELETE FROM test;
SELECT * FROM test;
ROLLBACK;
SELECT * FROM test; 

DELETE FROM test;
INSERT INTO test(info) VALUES ('after delete');
SELECT * FROM test; 
TRUNCATE TABLE test;
INSERT INTO test(info) VALUES ('after truncate');
SELECT * FROM test;
DROP TABLE test;

INSERT INTO branches (branch_name) VALUES
('Main Branch'),
('City Center'),
('Westside');

INSERT INTO managers (manager_name, branch_id) VALUES
('Anita',   1),
('Vikram', 1),
('Deepak',  2),
('Madhan', 3);

INSERT INTO customers (name, address) VALUES
('Ashwin', '14 Gandhi Road, Chennai'),
('Bala', '88 Park Street, Pune'),
('Arjun', '23 Anna nagar, Chennai'),
('Ranjith',  '50 Civil Lines, Mumbai');

INSERT INTO accounts (account_no, customer_id, branch_id, manager_id, account_type, balance, opened_date) VALUES
('AC1001', 1, 1, 1, 'SAVINGS', 25000, '2026-10-15'),
('AC1002', 2, 2, 3, 'CURRENT', 12000, '2026-11-02'),
('AC1003', 3, 3, 4, 'FIXED',   60000, '2026-11-20'),
('AC1004', 4, 1, 2, 'SAVINGS',  8000, '2026-12-05'),
('AC2005', 1, 1, 1, 'FIXED',   40000, '2026-07-10');


SELECT account_no, balance FROM accounts WHERE account_no = 'AC1002';
UPDATE accounts SET balance = 18500.00 WHERE account_no = 'AC1002';
SELECT account_no, balance FROM accounts WHERE account_no = 'AC1002';

INSERT INTO accounts (account_no, customer_id, branch_id, manager_id, account_type, balance, opened_date)
VALUES ('AC9999', 4, 3, 4, 'SAVINGS', 0.00, '2026-12-10');
SELECT * FROM accounts WHERE account_no = 'AC9999';
DELETE FROM accounts WHERE account_no = 'AC9999';
SELECT * FROM accounts WHERE account_no = 'AC9999';

SELECT
    a.account_no,
    c.name,
    c.address,
    a.account_type,
    a.balance,
    a.opened_date
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
WHERE a.opened_date BETWEEN '2026-10-01' AND '2026-12-31'
  AND a.balance > 10000.00
  AND a.account_type IN ('SAVINGS', 'FIXED')
  AND (c.address LIKE '%Mumbai%' OR a.account_no LIKE 'AC100%');
 