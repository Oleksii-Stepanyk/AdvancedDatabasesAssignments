CREATE OR REPLACE VIEW vw_flagged_transactions AS
SELECT
    fa.alert_id,
    fa.created_at AS alert_time,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    a.account_id,
    a.account_number,
    a.status AS account_status,
    t.transaction_id,
    t.amount,
    t.currency,
    t.merchant_category,
    t.merchant_country,
    fa.risk_score,
    fa.reason AS alert_reason,
    fa.alert_status
FROM fraud_alerts fa
JOIN transactions t ON fa.transaction_id = t.transaction_id
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE (fa.alert_status = 'PENDING' or fa.alert_status = 'UNDER_REVIEW')
  AND t.status = 'FLAGGED';

CREATE OR REPLACE VIEW vw_recent_transactions AS
SELECT
    t.transaction_id,
    a.account_number,
    c.first_name || ' ' || c.last_name AS customer_name,
    t.amount,
    t.currency,
    t.merchant_category,
    t.merchant_country,
    t.status,
    t.transaction_at
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.transaction_at >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY t.transaction_at DESC;

CREATE MATERIALIZED VIEW mv_daily_fraud_summary AS
WITH daily_risky_customers AS (
    SELECT 
        DATE(t.transaction_at) AS transaction_date,
        a.customer_id,
        SUM(t.risk_score) AS total_daily_risk
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE t.risk_score > 80
    GROUP BY DATE(t.transaction_at), a.customer_id
),
top_risky_aggregated AS (
    SELECT 
        transaction_date,
        ARRAY_AGG(customer_id ORDER BY total_daily_risk DESC)[1:3] AS top_risky_customers
    FROM daily_risky_customers
    GROUP BY transaction_date
)
SELECT
    DATE(t.transaction_at) AS transaction_date,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_transaction_amount,
    COUNT(CASE WHEN t.risk_score > 80 THEN 1 END) AS total_fraud_attempts,
    COALESCE(SUM(CASE WHEN t.risk_score > 80 THEN t.amount END), 0.00) AS total_fraud_amount,
    ROUND(AVG(t.risk_score), 2) AS average_risk_score,
    COUNT(fa.alert_id) AS total_generated_alerts,
    tr.top_risky_customers
FROM transactions t
LEFT JOIN fraud_alerts fa ON t.transaction_id = fa.transaction_id
LEFT JOIN top_risky_aggregated tr ON DATE(t.transaction_at) = tr.transaction_date
GROUP BY DATE(t.transaction_at), tr.top_risky_customers
ORDER BY transaction_date DESC;

CREATE UNIQUE INDEX idx_mv_daily_fraud_summary_date
ON mv_daily_fraud_summary (transaction_date);