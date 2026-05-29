CREATE OR REPLACE PROCEDURE freeze_fraudulent_account(p_account_id BIGINT)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE accounts
    SET status = 'FROZEN'
    WHERE account_id = p_account_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Account with ID % not found.', p_account_id;
    END IF;

    UPDATE cards
    SET status = 'BLOCKED'
    WHERE account_id = p_account_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No cards with associated ID % found.', p_account_id;
    END IF;

    UPDATE transactions
    SET status = 'DECLINED'
    WHERE account_id = p_account_id
      AND status IN ('PENDING', 'FLAGGED');

    UPDATE fraud_alerts fa
    SET alert_status = 'RESOLVED'
    FROM transactions t
    WHERE fa.transaction_id = t.transaction_id
      AND t.account_id = p_account_id
      AND fa.alert_status = 'PENDING';

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Transaction rolled back due to error: %', SQLERRM;
        RAISE;
END;
$$;