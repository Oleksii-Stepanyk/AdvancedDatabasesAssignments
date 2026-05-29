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

CREATE MATERIALIZED VIEW mv_daily_fraud_summary AS
SELECT
    DATE(t.transaction_at) AS transaction_date,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_transaction_amount,
    COUNT(CASE WHEN t.risk_score > 80 THEN 1 END) AS total_fraud_attempts,
    COALESCE(SUM(CASE WHEN t.risk_score > 80 THEN t.amount END), 0.00) AS total_fraud_amount,
    ROUND(AVG(t.risk_score), 2) AS average_risk_score,
    COUNT(fa.alert_id) AS total_generated_alerts
FROM transactions t
LEFT JOIN fraud_alerts fa ON t.transaction_id = fa.transaction_id
GROUP BY DATE(t.transaction_at)
ORDER BY transaction_date DESC;

CREATE UNIQUE INDEX idx_mv_daily_fraud_summary_date
ON mv_daily_fraud_summary (transaction_date);