-- Let's create a customer from Ukraine and give them an active account.
INSERT INTO customers (customer_id, first_name, last_name, email, birth_date, country_code, created_at, is_active)
VALUES (99999, 'John', 'Doe', 'john.doe@example.com', '1990-05-15', 'UKR', CURRENT_TIMESTAMP, TRUE);
INSERT INTO accounts (account_id, customer_id, account_number, currency, balance, status, opened_at)
VALUES (6900, 99999, 'UA99001234567890', 'USD', 15000.00, 'ACTIVE', CURRENT_TIMESTAMP);
INSERT INTO cards (card_id, account_id, card_number_hash, card_type, status, expiration_date)
VALUES (4500, 6900, 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855', 'DEBIT', 'ACTIVE', '2030-12-31');

-- Scenario A: A normal, safe transaction (Low value, domestic country)
INSERT INTO transactions (transaction_id, account_id, card_id, amount, currency, merchant_category, merchant_country, status, transaction_at, created_at)
VALUES (10001, 6900, 4500, 50.00, 'USD', 'AHIS7340', 'UKR', 'PENDING', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

-- Scenario B: Fraud attack (High value OR international country mismatch)
-- This should immediately trigger our risk engine and push the score to 95.
INSERT INTO transactions (transaction_id, account_id, card_id, amount, currency, merchant_category, merchant_country, status, transaction_at, created_at)
VALUES (10002, 6900, 4500, 12000.00, 'USD', 'USDA6940', 'USA', 'PENDING', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

-- Let's check the real-time operational view.
-- EXPECTED RESULT: Transaction 10002 shows up here with a Risk Score of 95 because
-- our AFTER INSERT trigger automatically flagged it and raised a fraud alert.
-- Transaction 10001 should NOT show up here.
SELECT *
FROM vw_flagged_transactions
WHERE account_id = 6900;

-- A fraud analyst reviews the view, confirms the threat, and hits the panic button.
-- This procedure will freeze account 6900 and move all its pending transactions to 'DECLINED'.
CALL freeze_fraudulent_account(6900);

-- Verify Account is Frozen (Expected status: 'FROZEN')
SELECT account_id, account_number, status, balance
FROM accounts
WHERE account_id = 6900;

-- Verify transactions are neutralized
-- (Expected: Transaction 10001 and 10002 should both be 'DECLINED' now)
SELECT transaction_id, amount, merchant_country, status, risk_score
FROM transactions
WHERE account_id = 6900;

-- Verify view is clear
-- (Expected Result: The alert is 'RESOLVED' and transactions are no longer 'FLAGGED')
SELECT *
FROM vw_flagged_transactions
WHERE account_id = 6900;

-- Check today's state before the new transactions
SELECT *
FROM mv_daily_fraud_summary
WHERE transaction_date = DATE(now());

-- Refresh the materialized view
CALL refresh_fraud_dashboard();

-- Check today's state after the new transactions
SELECT *
FROM mv_daily_fraud_summary
WHERE transaction_date = DATE(now());