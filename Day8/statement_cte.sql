USE bank_lab;

WITH monthly_txns AS (
    SELECT
        t.txn_id,
        t.account_id,
        a.account_holder,
        t.txn_type,
        t.amount,
        t.balance_after,
        t.txn_time,
        DATE_FORMAT(t.txn_time, '%Y-%m') AS statement_month
    FROM transactions_log t
    JOIN accounts a
        ON a.account_id = t.account_id
    WHERE t.txn_time >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
      AND t.txn_time <  DATE_ADD(DATE_FORMAT(CURRENT_DATE, '%Y-%m-01'), INTERVAL 1 MONTH)
)
SELECT
    statement_month,
    account_id,
    account_holder,
    ROW_NUMBER() OVER (
        PARTITION BY account_id, statement_month
        ORDER BY txn_time ASC, txn_id ASC
    ) AS txn_seq,
    txn_id,
    txn_time,
    txn_type,
    amount,
    LAG(balance_after) OVER (
        PARTITION BY account_id, statement_month
        ORDER BY txn_time ASC, txn_id ASC
    ) AS previous_balance,
    balance_after AS current_balance,
    balance_after - COALESCE(
        LAG(balance_after) OVER (
            PARTITION BY account_id, statement_month
            ORDER BY txn_time ASC, txn_id ASC
        ),
        balance_after - CASE WHEN txn_type = 'CREDIT' THEN amount ELSE -amount END
    ) AS net_change
FROM monthly_txns
ORDER BY account_id, txn_seq;