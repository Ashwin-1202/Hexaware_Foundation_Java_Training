USE pract;

CREATE TABLE customers (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(120) NOT NULL,
    date_of_birth DATE         NULL,
    segment       VARCHAR(40)  NULL
);

CREATE TABLE products (
    product_id       INT AUTO_INCREMENT PRIMARY KEY,
    product_name     VARCHAR(120) NOT NULL UNIQUE,
    line_of_business VARCHAR(60)  NOT NULL
);

CREATE TABLE agents (
    agent_id   INT AUTO_INCREMENT PRIMARY KEY,
    agent_name VARCHAR(120) NOT NULL,
    region     VARCHAR(60)  NOT NULL
);

CREATE TABLE policies (
    policy_id      INT AUTO_INCREMENT PRIMARY KEY,
    policy_number  VARCHAR(32)    NOT NULL UNIQUE,
    customer_id    INT            NOT NULL,
    product_id     INT            NOT NULL,
    agent_id       INT            NOT NULL,
    status         ENUM('ACTIVE', 'EXPIRED', 'CANCELLED', 'PENDING') NOT NULL DEFAULT 'ACTIVE',
    start_date     DATE           NOT NULL,
    expiry_date    DATE           NOT NULL,
    annual_premium DECIMAL(12, 2) NOT NULL,
    CONSTRAINT fk_policies_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_policies_product  FOREIGN KEY (product_id)  REFERENCES products (product_id),
    CONSTRAINT fk_policies_agent    FOREIGN KEY (agent_id)    REFERENCES agents (agent_id)
);

CREATE TABLE claims (
    claim_id     INT AUTO_INCREMENT PRIMARY KEY,
    policy_id    INT            NOT NULL,
    claim_date   DATE           NOT NULL,
    claim_amount DECIMAL(12, 2) NOT NULL,
    claim_status ENUM('OPEN', 'APPROVED', 'PAID', 'REJECTED') NOT NULL DEFAULT 'OPEN',
    CONSTRAINT fk_claims_policy FOREIGN KEY (policy_id) REFERENCES policies (policy_id)
);

-- 1. Policies expiring in the next 30 days
SELECT
    p.policy_id,
    p.policy_number,
    c.full_name,
    pr.product_name,
    p.expiry_date
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN products pr ON p.product_id = pr.product_id
WHERE p.status = 'ACTIVE'
  AND p.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

-- 2. Premium per product
SELECT
    pr.product_name,
    COUNT(p.policy_id) AS total_policies,
    SUM(p.annual_premium) AS total_premium
FROM products pr
JOIN policies p ON pr.product_id = p.product_id
WHERE p.status = 'ACTIVE'
GROUP BY pr.product_name;

-- 3. Customers with more than 1 active policy
SELECT
    c.full_name,
    COUNT(p.policy_id) AS active_policies
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
WHERE p.status = 'ACTIVE'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(p.policy_id) > 1;

-- 4. Claim ratio per product
SELECT
    pr.product_name,
    SUM(p.annual_premium) AS total_premium,
    SUM(cl.claim_amount) AS total_claims,
    ROUND(SUM(cl.claim_amount) / SUM(p.annual_premium), 2) AS claim_ratio
FROM products pr
LEFT JOIN policies p ON pr.product_id = p.product_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name;

-- 5. Policies without claims
SELECT
    p.policy_id,
    p.policy_number,
    c.full_name,
    p.annual_premium
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;

-- 6. Average premium by age (raw/unbanded)
SELECT
    c.customer_id,
    c.full_name,
    ROUND(AVG(p.annual_premium), 2) AS avg_premium
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.full_name;

-- 7. Monthly new policies
SELECT
    DATE_FORMAT(p.start_date, '%m-%Y') AS month_year,
    COUNT(p.policy_id) AS new_policies
FROM policies p
JOIN products pr ON p.product_id = pr.product_id
GROUP BY month_year;

-- 8. Top 5 agents by premium
SELECT
    a.agent_name,
    SUM(p.annual_premium) AS total_premium
FROM agents a
JOIN policies p ON a.agent_id = p.agent_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC
LIMIT 5;

-- Task 2
SELECT
    policy_id,
    CONCAT(SUBSTRING(policy_number, 1, 3), '****', SUBSTRING(policy_number, -2)) AS masked_policy_number
FROM policies;

SELECT
    policy_id,
    expiry_date,
    DATEDIFF(expiry_date, CURDATE()) AS days_left
FROM policies
WHERE expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

SELECT
    policy_number,
    annual_premium,
    CASE
        WHEN annual_premium < 15000 THEN 'Low'
        WHEN annual_premium <= 35000 THEN 'Medium'
        ELSE 'High'
    END AS premium_tier
FROM policies;

-- Task 3
SELECT
    pr.product_name,
    SUM(p.annual_premium) AS total_premium,
    SUM(cl.claim_amount) AS total_claims,
    ROUND(SUM(cl.claim_amount) / SUM(p.annual_premium), 2) AS claim_ratio
FROM products pr
LEFT JOIN policies p ON pr.product_id = p.product_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name
HAVING SUM(cl.claim_amount) / SUM(p.annual_premium) > 0.60;

SELECT 
pr.product_name, 
a.agent_name 
FROM products pr
 CROSS JOIN agents a;
