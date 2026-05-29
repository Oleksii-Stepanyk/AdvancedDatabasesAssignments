CREATE OR REPLACE PROCEDURE refresh_fraud_dashboard()
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW CONCURRENTLY mv_daily_fraud_summary;

    INSERT INTO audit_log (table_name, operation, changed_at)
    VALUES ('mv_daily_fraud_summary', 'REFRESH_CONCURRENTLY', CURRENT_TIMESTAMP);
END;
$$;

CREATE EXTENSION IF NOT EXISTS pg_cron;

SELECT cron.schedule(
    'refresh-daily-fraud-summary-job',
    '5 0 * * *',
    'CALL refresh_fraud_dashboard();'
);

SELECT * FROM cron.job;