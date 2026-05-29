import argparse
import csv
from pathlib import Path
from typing import Iterable

import psycopg2
from psycopg2.extensions import connection as PgConnection
from psycopg2.extras import execute_values

TABLES_SCHEMA = {
    "customers": [
        "customer_id", "first_name", "last_name", "email", 
        "birth_date", "country_code", "created_at", "is_active"
    ],
    "accounts": [
        "account_id", "customer_id", "account_number", 
        "currency", "balance", "status", "opened_at"
    ],
    "cards": [
        "card_id", "account_id", "card_number_hash", 
        "card_type", "status", "expiration_date"
    ],
    "transactions": [
        "transaction_id", "account_id", "card_id", "amount", 
        "currency", "merchant_category", "merchant_country", 
        "status", "risk_score", "transaction_at", "created_at"
    ]
}

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Load banking CSV files into PostgreSQL.")
    parser.add_argument("--host", default="localhost")
    parser.add_argument("--port", type=int, default=5432)
    parser.add_argument("--database", required=True)
    parser.add_argument("--user", required=True)
    parser.add_argument("--password", required=True)
    
    parser.add_argument("--customers-csv", type=Path, default="./sample_data/customers.csv")
    parser.add_argument("--accounts-csv", type=Path, default="./sample_data/accounts.csv")
    parser.add_argument("--cards-csv", type=Path, default="./sample_data/cards.csv")
    parser.add_argument("--transactions-csv", type=Path, default="./sample_data/transactions.csv")
    
    parser.add_argument("--batch-size", type=int, default=5_000)
    parser.add_argument("--truncate", action="store_true", help="Delete existing table data before loading.")
    return parser.parse_args()

def connect(args: argparse.Namespace) -> PgConnection:
    return psycopg2.connect(
        host=args.host,
        port=args.port,
        dbname=args.database,
        user=args.user,
        password=args.password,
    )

def validate_csv_header(csv_path: Path, expected_columns: list[str]) -> None:
    if not csv_path.exists():
        raise FileNotFoundError(f"CSV file not found: {csv_path}")
    with csv_path.open("r", encoding="utf-8-sig", newline="") as file:
        reader = csv.reader(file)
        header = next(reader, None)
    if header != expected_columns:
        raise ValueError(f"Invalid header in {csv_path}.\nExpected: {expected_columns}\nActual:   {header}")

def batched_rows(csv_path: Path, columns: list[str], batch_size: int) -> Iterable[list[tuple]]:
    with csv_path.open("r", encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)
        batch = []
        for row in reader:
            batch.append(tuple(row[column] or None for column in columns))
            if len(batch) >= batch_size:
                yield batch
                batch = []
        if batch:
            yield batch

def truncate_tables(conn: PgConnection) -> None:
    print("Truncating existing data...")
    with conn.cursor() as cur:
        cur.execute("""
            TRUNCATE TABLE transactions, cards, accounts, customers 
            RESTART IDENTITY CASCADE;
        """)
    conn.commit()

def sync_sequences(conn: PgConnection) -> None:
    print("Synchronizing primary key identity sequences...")
    with conn.cursor() as cur:
        for table, cols in TABLES_SCHEMA.items():
            pk = cols[0]
            query = f"""
                SELECT setval(
                    pg_get_serial_sequence('{table}', '{pk}'), 
                    COALESCE(MAX({pk}), 1), 
                    MAX({pk}) IS NOT NULL
                ) FROM {table};
            """
            cur.execute(query)
    conn.commit()

def insert_csv(conn: PgConnection, table_name: str, csv_path: Path, batch_size: int) -> int:
    columns = TABLES_SCHEMA[table_name]
    column_sql = ", ".join(columns)
    insert_sql = f"INSERT INTO {table_name} ({column_sql}) VALUES %s ON CONFLICT DO NOTHING;"

    inserted_rows = 0
    with conn.cursor() as cur:
        for batch in batched_rows(csv_path, columns, batch_size):
            execute_values(cur, insert_sql, batch, page_size=batch_size)
            inserted_rows += len(batch)
    conn.commit()
    print(f"Loaded {inserted_rows:,} rows into {table_name}.")
    return inserted_rows

def main() -> None:
    args = parse_args()
    file_map = {
        "customers": args.customers_csv,
        "accounts": args.accounts_csv,
        "cards": args.cards_csv,
        "transactions": args.transactions_csv
    }

    for table, path in file_map.items():
        validate_csv_header(path, TABLES_SCHEMA[table])

    with connect(args) as conn:
        if args.truncate:
            truncate_tables(conn)

        for table in ["customers", "accounts", "cards", "transactions"]:
            insert_csv(conn, table, file_map[table], args.batch_size)
            
        sync_sequences(conn)

    print("Database seeding completed successfully.")

if __name__ == "__main__":
    main()