# Documentation

## Architecture

```
Raw CSV Files (day_1.csv, day_2.csv, day_3.csv)
        ↓
Bronze Layer (bronze_orders)
        ↓
Silver Layer (silver_orders, silver_rejected_orders)
        ↓
Gold Layer (gold_sales_daily, gold_sales_region, gold_sales_category, gold_customer_metrics)
        ↓
Analytics & Dashboard
```

## Data Flow

1. CSV files are uploaded to `/Volumes/workspace/default/sample_data/`.
2. Auto Loader (Spark Structured Streaming with `cloudFiles`) picks up new CSV files incrementally and writes them into `bronze_orders` with `ingestion_timestamp` and `source_file_name` metadata columns.
3. A temporary view `silver_prep` deduplicates the new bronze records using `ROW_NUMBER()` partitioned by `Row ID`, standardizes text fields to lowercase, and casts columns to proper types.
4. Valid records from `silver_prep` are merged into `silver_orders` using `MERGE INTO` to prevent duplicates. Invalid records are inserted into `silver_rejected_orders`.
5. Gold tables aggregate silver data into daily, regional, category, and customer-level summaries.
6. Analytical queries use window functions (`ROW_NUMBER`, `LAG`, `SUM() OVER`) on the gold and silver tables.

## Data Quality Rules

Records in `silver_prep` are split based on the following rules:

| Rule | Valid (silver_orders) | Invalid (silver_rejected_orders) |
|---|---|---|
| Sales | `sales >= 0` | `sales < 0` or `NULL` |
| Quantity | `quantity > 0` | `quantity <= 0` or `NULL` |
| Ship Date | `ship_date >= order_date` | `ship_date < order_date` or `NULL` |
| Order Date | Not `NULL` | `NULL` |
| Order ID | Not `NULL` | `NULL` |

## Assumptions

- Before executing any notebooks, the file `day_1.csv` must be uploaded to the volume at `/Volumes/workspace/default/sample_data/`.
- The folder `checkpoints/bronze_orders/` must be manually created inside the `/Volumes/workspace/default/sample_data/` volume before running the Auto Loader.
- The Superstore dataset from Kaggle is used as the source data.
- The dataset is split into `day_1.csv`, `day_2.csv`, and `day_3.csv` to simulate daily incremental loads.
- `Row ID` is unique per record and is used as the key for deduplication and merge operations.
- Databricks Free Edition is used with Unity Catalog enabled (`workspace` catalog, `default` schema for volumes).

## Limitations

- Auto Loader requires a checkpoint directory; if the checkpoint is deleted, all files will be reprocessed.
- The `silver_prep` view is a `TEMP VIEW` and does not persist between sessions — it must be recreated each time the silver notebook runs.
- Gold tables are fully rebuilt (`CREATE OR REPLACE`) on each run rather than incrementally updated.
- The dashboard is built using Databricks native dashboarding and cannot be exported as code.
