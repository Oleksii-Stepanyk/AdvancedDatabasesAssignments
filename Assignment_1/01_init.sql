CREATE TABLE customers (
    customer_id bigint primary key,
    first_name varchar(64) not null,
    last_name varchar(64),
    email varchar(64) not null unique, -- add check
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
    status varchar(16),
    opened_at timestamp
);

create table cards (
    card_id bigint primary key,
    account_id bigint references accounts(account_id),
    card_number_hash varchar(32) not null unique, -- add check
    card_type varchar(16),
    status varchar(16),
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
    status varchar(16),
    risk_score int,
    transaction_at timestamp,
    created_at timestamp
);

create table transaction_status_history (
    history_id bigint primary key,
    transaction_id bigint references transactions(transaction_id),
    old_status varchar(16),
    new_status varchar(16),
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
    risk_score int,
    alert_status varchar(16),
    created_at timestamp
);
