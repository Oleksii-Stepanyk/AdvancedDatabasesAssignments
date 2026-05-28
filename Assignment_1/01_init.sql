CREATE TABLE customers (
    customer_id bigint primary key,
    first_name varchar(64) not null,
    last_name varchar(64),
    email varchar(64) not null unique CONSTRAINT valid_email CHECK ((email ~* '^[A-Za-z0-9._%-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,4}$')),
    birth_date date,
    country_code varchar(3),
    created_at timestamp,
    is_active bool
);

create table audit_log (
    audit_id bigint primary key,
    customer_id bigint references customers(customer_id),
    table_name varchar(32) not null,
    operation varchar(16) not null,
    old_value json,
    new_value json,
    changed_at timestamp
);

create table accounts (
    account_id bigint primary key,
    customer_id bigint references customers(customer_id),
    account_number varchar(64) not null unique,
    currency varchar(4) not null,
    balance decimal,
    status varchar(8) not null CONSTRAINT valid_status CHECK (upper(status) IN ('PENDING', 'APPROVED', 'DECLINED', 'FLAGGED')),
    opened_at timestamp
);

create table cards (
    card_id bigint primary key,
    account_id bigint references accounts(account_id),
    card_number_hash varchar(64) not null unique CHECK (card_number_hash ~* '^[0-9a-f]{64}$'),
    card_type varchar(16) not null CONSTRAINT valid_card_type CHECK (upper(card_type) IN ('DEBIT', 'CREDIT', 'PREPAID', 'CHARGE')),
    status varchar(8) not null CONSTRAINT valid_status CHECK (upper(status) IN ('PENDING', 'APPROVED', 'DECLINED', 'FLAGGED')),
    expiration_date date
);

create table transactions (
    transaction_id bigint primary key,
    account_id bigint references accounts(account_id),
    card_id bigint references cards(card_id),
    amount decimal,
    currency varchar(4) not null,
    merchant_category varchar(8),
    merchant_country varchar(3),
    status varchar(8) not null CONSTRAINT valid_status CHECK (upper(status) IN ('PENDING', 'APPROVED', 'DECLINED', 'FLAGGED')),
    risk_score int not null check (risk_score > 0 and risk_score <= 10),
    transaction_at timestamp,
    created_at timestamp
);

create table transaction_status_history (
    history_id bigint primary key,
    transaction_id bigint references transactions(transaction_id),
    old_status varchar(8) not null CONSTRAINT valid_status CHECK (upper(old_status) IN ('PENDING', 'APPROVED', 'DECLINED', 'FLAGGED')),
    new_status varchar(8) not null CONSTRAINT valid_status CHECK (upper(new_status) IN ('PENDING', 'APPROVED', 'DECLINED', 'FLAGGED')),
    CONSTRAINT check_status_update CHECK (old_status != new_status),
    changed_at timestamp,
    changed_by varchar(32)
);

create table fraud_rules(
    rule_id bigint primary key,
    rule_name varchar(32),
    rule_type varchar(16),
    threshold_value int,
    is_active bool
);

create table fraud_alerts (
    alert_id bigint primary key,
    transaction_id bigint references transactions(transaction_id),
    rule_id bigint references fraud_rules(rule_id),
    reason varchar(32),
    risk_score int not null check (risk_score > 0 and risk_score <= 10),
    alert_status varchar(16),
    created_at timestamp
);