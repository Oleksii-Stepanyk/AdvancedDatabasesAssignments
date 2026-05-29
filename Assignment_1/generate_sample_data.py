import csv
import random
import hashlib
from datetime import datetime, timedelta
from zipfile import Path
from faker import Faker

fake = Faker()

# Configuration
NUM_CUSTOMERS = 250
NUM_TRANSACTIONS = 5000
COUNTRIES = ['UKR', 'USA', 'FRA', 'DEU', 'POL', 'CAN', 'GBR']
CURRENCIES = ['UAH', 'USD', 'EUR']
CARD_TYPES = ['DEBIT', 'CREDIT', 'PREPAID', 'CHARGE']

def generate_data():
    print("Generating Customers...")
    customers = []
    for cid in range(1, NUM_CUSTOMERS + 1):
        email = f"{fake.user_name()}{cid}@{fake.domain_word()}.com"
        created_at = fake.date_time_between(start_date='-2y', end_date='-1y')
        customers.append({
            "customer_id": cid,
            "first_name": fake.first_name(),
            "last_name": fake.last_name(),
            "email": email,
            "birth_date": fake.date_of_birth(minimum_age=18, maximum_age=80).isoformat(),
            "country_code": random.choice(COUNTRIES),
            "created_at": created_at.isoformat(sep=' '),
            "is_active": random.choice([True, True, True, False])
        })

    print("Generating Accounts...")
    accounts = []
    account_id = 1
    for customer in customers:
        for _ in range(random.randint(1, 3)):
            opened_at = fake.date_time_between(
                start_date=datetime.fromisoformat(customer["created_at"]), 
                end_date='now'
            )
            accounts.append({
                "account_id": account_id,
                "customer_id": customer["customer_id"],
                "account_number": fake.iban(),
                "currency": random.choice(CURRENCIES),
                "balance": round(random.uniform(100, 50000), 2),
                "status": 'ACTIVE',
                "opened_at": opened_at.isoformat(sep=' ')
            })
            account_id += 1

    print("Generating Cards...")
    cards = []
    card_id = 1
    for account in accounts:
        for _ in range(random.randint(1, 2)):
            raw_card = fake.credit_card_number()
            card_hash = hashlib.sha256(raw_card.encode()).hexdigest()
            cards.append({
                "card_id": card_id,
                "account_id": account["account_id"],
                "card_number_hash": card_hash,
                "card_type": random.choice(CARD_TYPES),
                "status": 'ACTIVE',
                "expiration_date": fake.date_between(start_date='now', end_date='+4y').isoformat()
            })
            card_id += 1

    print(f"Generating {NUM_TRANSACTIONS} Transactions...")
    transactions = []
    account_lookup = {acc["account_id"]: acc for acc in accounts}
    customer_lookup = {cust["customer_id"]: cust for cust in customers}
    
    for txn_id in range(1, NUM_TRANSACTIONS + 1):
        card = random.choice(cards)
        account = account_lookup[card["account_id"]]
        customer = customer_lookup[account["customer_id"]]
        
        currency = account["currency"]
        merchant_country = customer["country_code"]
        amount = round(random.uniform(5, 500), 2)
        risk_score = None

        roll_amount = random.random()
        if roll_amount < 0.02:
            amount = round(random.uniform(50001, 500000), 2)
            currency = random.choice(CURRENCIES)
        elif roll_amount < 0.07:
            amount = round(random.uniform(10001, 49999), 2)
            currency = random.choice(['USD', 'EUR'])

        if random.random() < 0.15:
            possible_foreign = [c for c in COUNTRIES if c != customer["country_code"]]
            merchant_country = random.choice(possible_foreign)

        transaction_at = fake.date_time_between(
            start_date=datetime.fromisoformat(account["opened_at"]), 
            end_date='now'
        )
        
        transactions.append({
            "transaction_id": txn_id,
            "account_id": account["account_id"],
            "card_id": card["card_id"],
            "amount": amount,
            "currency": currency,
            "merchant_category": fake.bban()[:8],
            "merchant_country": merchant_country,
            "status": 'PENDING',
            "risk_score": risk_score,
            "transaction_at": transaction_at.isoformat(sep=' '),
            "created_at": (transaction_at + timedelta(seconds=1)).isoformat(sep=' ')
        })

    files = {
        "./sample_data/customers.csv": customers,
        "./sample_data/accounts.csv": accounts,
        "./sample_data/cards.csv": cards,
        "./sample_data/transactions.csv": transactions
    }
    
    for filename, data in files.items():
        with open(filename, 'w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=data[0].keys())
            writer.writeheader()
            writer.writerows(data)
        print(f"Exported {len(data)} rows to {filename}")

if __name__ == "__main__":
    generate_data()