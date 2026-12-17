-- Day 5 Assignment Set-2 
-- Done by Ashwin V
CREATE DATABASE bank_branch_db;
USE bank_branch_db;
CREATE TABLE branches (
    branch_id   INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE managers (
    manager_id  INT AUTO_INCREMENT PRIMARY KEY,
    manager_name VARCHAR(100) NOT NULL,
    branch_id   INT NOT NULL,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(120) NOT NULL,
    address     VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE accounts (
    account_id   INT AUTO_INCREMENT PRIMARY KEY,
    account_no   VARCHAR(20) NOT NULL UNIQUE,
    customer_id  INT NOT NULL,
    branch_id    INT NOT NULL,
    manager_id   INT NOT NULL,
    account_type VARCHAR(20) NOT NULL CHECK (account_type IN ('SAVINGS', 'CURRENT', 'FIXED')),
    balance      DECIMAL(15,2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0.00),
    opened_date  DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id)   REFERENCES branches(branch_id),
    FOREIGN KEY (manager_id)  REFERENCES managers(manager_id)
);

CREATE TABLE test(
    id   INT AUTO_INCREMENT PRIMARY KEY,
    info VARCHAR(40) NOT NULL
);
 
ALTER TABLE customers
ADD COLUMN kyc_status VARCHAR(20) NOT NULL DEFAULT 'PENDING';
RENAME TABLE customers TO bank_customers;
ALTER TABLE accounts DROP CHECK accounts_chk_2;
SHOW CREATE TABLE accounts;