CREATE OR REPLACE FUNCTION calculate_transaction_risk_score(p_transaction_id BIGINT)
    RETURNS INT AS
$$
DECLARE
    v_amount           DECIMAL;
    v_currency         VARCHAR(4);
    v_merchant_country VARCHAR(3);
    v_customer_country VARCHAR(3);
    v_risk_score       INT := 15;
BEGIN
    SELECT t.amount, t.merchant_country, c.country_code, t.currency
    INTO v_amount, v_merchant_country, v_customer_country, v_currency
    FROM transactions t
             JOIN accounts a ON t.account_id = a.account_id
             JOIN customers c ON a.customer_id = c.customer_id
    WHERE t.transaction_id = p_transaction_id;

    IF NOT FOUND THEN
        RETURN 0;
    END IF;

    IF v_amount > 50000.00 OR
           (v_amount > 10000.00 and upper(v_currency) != 'UAH') THEN
        v_risk_score := 95;
    ELSEIF v_merchant_country != v_customer_country THEN
        v_risk_score := 85;
    END IF;

    RETURN v_risk_score;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION trg_evaluate_transaction_risk()
    RETURNS TRIGGER AS
$$
DECLARE
    v_calculated_score INT;
BEGIN
    v_calculated_score := calculate_transaction_risk_score(NEW.transaction_id);

    UPDATE transactions
    SET risk_score = v_calculated_score
    WHERE transaction_id = NEW.transaction_id;

    IF v_calculated_score > 90 THEN
        INSERT INTO fraud_alerts (transaction_id,
                                  rule_id,
                                  reason,
                                  risk_score,
                                  alert_status,
                                  created_at)
        VALUES (NEW.transaction_id,
                NULL,
                'High-value transaction detected.',
                v_calculated_score,
                'PENDING',
                CURRENT_TIMESTAMP);

        UPDATE transactions
        SET status = 'FLAGGED'
        WHERE transaction_id = NEW.transaction_id;
    ELSEIF v_calculated_score > 80 THEN
        INSERT INTO fraud_alerts (transaction_id,
                                  rule_id,
                                  reason,
                                  risk_score,
                                  alert_status,
                                  created_at)
        VALUES (NEW.transaction_id,
                NULL,
                'International transaction detected.',
                v_calculated_score,
                'PENDING',
                CURRENT_TIMESTAMP);

        UPDATE transactions
        SET status = 'FLAGGED'
        WHERE transaction_id = NEW.transaction_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_transaction_insert
    AFTER INSERT
    ON transactions
    FOR EACH ROW
EXECUTE FUNCTION trg_evaluate_transaction_risk();

CREATE OR REPLACE FUNCTION trg_log_transaction_status_history()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status IS DISTINCT FROM NEW.status THEN
        INSERT INTO transaction_status_history (
            transaction_id, old_status, new_status, changed_at, changed_by
        ) VALUES (
            NEW.transaction_id, OLD.status, NEW.status, CURRENT_TIMESTAMP, CURRENT_USER
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_transaction_status_change
    AFTER UPDATE OF status ON transactions
    FOR EACH ROW
EXECUTE FUNCTION trg_log_transaction_status_history();