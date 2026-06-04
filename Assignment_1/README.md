# Project Overview

Simple banking system with an anti-fraud capabilities.

The project demonstrates one simple flow:
```
Transaction added
-> Score Evaluated
-> If score high, mark as fraud
-> Optionally, freeze fradulent account
```

The project also contains views for flagged transactions and daily fraud statistics

Materialized view gets updated on daily basis using cronjob in `pg_cron`

# Setup

### Requirements:
 - Docker with compose
 - Python with Faker and psycopg2 installed

### Steps
1. Create database with `docker compose up -d`
2. Execute queries in `01_init.sql, 02_functions_triggers.sql, 03_procedures.sql`
3. Execute 
    ```
    python generate_sample_data.py
    ```
4. Execute
    ```
    python load_banking_data.py \
        --host localhost \
        --port 5432 \
        --database postgres \
        --user postgres \
        --password supersecurepassword \
        --truncate
    ```
5. Execute queries in `04_views.sql, 05_bonus.sql`

Now, our system is ready to action, you can execute queries, inspect views, trigger functions, call procedures.

As an example of usage, there is a flow created with queries in `06_example.sql` 

# Assumptions

There are several constrains in mind, that aren't explicitly implemented or tracked in the DB
 - `country_code` and `merchant_code` fields expects data `ISO 3166-1 alpha-3` format (3 uppercase letters)
 - `risk_score` can be any value between 0 and 100 during the insertion, it still be evaluated by our trigger
 - the transaction and the account assosiated with it has the same currency
 - `audit_log` table never updated manually, the data inserted by triggers, functions or procedures
 - it is optional to associate any `fraud_rule` to `fraud_alert`. Fraud alert can be standalone, without rules in mind

# Fraud Logic

In my implementation there is a simple flow of fraud identification.

After the transaction inserted, the implemented `after_transaction_insert` trigger calls `calculate_transaction_risk_score` which evaluates risk score.

### Calculation Logic
 - Default risk score is low and equals 15
 - If `merchant_country` doesn't match `country_code` (customers country), then it's an international transaction and it's risk score equals 85
 - If the transaction amount is 10000 and it's currency EUR or USD, then it's risk score is set to 95
 - If the transaction amount is 50000, then it's risk score is set to 95

### Fraud Creation and Types
After evaluation, the system determines if fraud report should be made:
 - Any transaction with the score higher than 80 marked `flagged` and fraud alert is created
 - System detects two types of frauds - international transaction and high-value transaction

# Refresh Strategy

Materialized view needs to be manually updated, which isn't always a convenient way. Sometimes, people forget to do that or it might simply take a long time. In order to automize that, I decided to use `pg_cron`.

No additional installation is needed, because it comes preinstalled in my docker image and already attached to the database.

`pg_cron` executes `refresh_fraud_dashboard` procedure every day at 00:05, which refreshes view and inserts record to `audit_log` table

# AI USAGE

### [Sample Data Generation and Insertion](https://gemini.google.com/share/7b5a7058fa0a)

### [Assignment Roadmap](https://gemini.google.com/share/f5ffa7c75f82)
