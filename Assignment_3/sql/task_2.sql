-- Queries for creation

%sql
CREATE OR REPLACE TEMP VIEW silver_prep AS
WITH Deduplicated AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY `Order ID` ORDER BY ingestion_timestamp DESC) as rn
    FROM bronze_orders
)
SELECT 
    `Row ID` AS row_id,
    `Order ID` AS order_id,
    TO_DATE(`Order Date`, 'M/d/yyyy') AS order_date, 
    TO_DATE(`Ship Date`, 'M/d/yyyy') AS ship_date,
    LOWER(TRIM(`Ship Mode`)) AS ship_mode,
    `Customer ID` AS customer_id,
    LOWER(TRIM(`Customer Name`)) AS customer_name,
    LOWER(TRIM(Segment)) AS segment,
    LOWER(TRIM(Country)) AS country,
    LOWER(TRIM(City)) AS city,
    LOWER(TRIM(State)) AS state,
    `Postal Code` AS postal_code,
    LOWER(TRIM(Region)) AS region,
    `Product ID` AS product_id,
    LOWER(TRIM(Category)) AS category,
    LOWER(TRIM(`Sub-Category`)) AS sub_category,
    LOWER(TRIM(`Product Name`)) AS product_name,
    TRY_CAST(Sales AS DOUBLE) AS sales,
    TRY_CAST(Quantity AS INT) AS quantity,
    TRY_CAST(Discount AS DOUBLE) AS discount,
    TRY_CAST(Profit AS DOUBLE) AS profit,
    ingestion_timestamp,
    source_file_name
FROM Deduplicated
WHERE rn = 1;

CREATE OR REPLACE TABLE silver_orders AS
SELECT *
FROM silver_prep
WHERE sales >= 0 
  AND quantity > 0 
  AND ship_date >= order_date;

CREATE OR REPLACE TABLE silver_rejected_orders AS
SELECT *
FROM silver_prep
WHERE 
    sales < 0 OR sales IS NULL
    OR quantity <= 0 OR quantity IS NULL
    OR ship_date < order_date 
    OR ship_date IS NULL 
    OR order_date IS NULL
    OR order_id IS NULL;

-- Queries for updates

CREATE OR REPLACE TEMP VIEW silver_prep AS
WITH NewData AS (
    SELECT * FROM bronze_orders
    WHERE ingestion_timestamp > (
        SELECT COALESCE(MAX(ingestion_timestamp), '1900-01-01') 
        FROM silver_orders
    )
),
Deduplicated AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY `Row ID` ORDER BY ingestion_timestamp DESC) as rn
    FROM NewData
)
SELECT 
    `Row ID` AS row_id,
    `Order ID` AS order_id,
    TO_DATE(`Order Date`, 'M/d/yyyy') AS order_date, 
    TO_DATE(`Ship Date`, 'M/d/yyyy') AS ship_date,
    LOWER(TRIM(`Ship Mode`)) AS ship_mode,
    `Customer ID` AS customer_id,
    LOWER(TRIM(`Customer Name`)) AS customer_name,
    LOWER(TRIM(Segment)) AS segment,
    LOWER(TRIM(Country)) AS country,
    LOWER(TRIM(City)) AS city,
    LOWER(TRIM(State)) AS state,
    `Postal Code` AS postal_code,
    LOWER(TRIM(Region)) AS region,
    `Product ID` AS product_id,
    LOWER(TRIM(Category)) AS category,
    LOWER(TRIM(`Sub-Category`)) AS sub_category,
    LOWER(TRIM(`Product Name`)) AS product_name,
    TRY_CAST(Sales AS DOUBLE) AS sales,
    TRY_CAST(Quantity AS INT) AS quantity,
    TRY_CAST(Discount AS DOUBLE) AS discount,
    TRY_CAST(Profit AS DOUBLE) AS profit,
    ingestion_timestamp,
    source_file_name
FROM Deduplicated
WHERE rn = 1;

MERGE INTO silver_orders AS target
USING (
    SELECT * FROM silver_prep
    WHERE sales >= 0 
      AND quantity > 0 
      AND ship_date >= order_date
) AS source
ON target.row_id = source.row_id
WHEN MATCHED THEN 
    UPDATE SET *
WHEN NOT MATCHED THEN 
    INSERT *;

INSERT INTO silver_rejected_orders
SELECT * FROM silver_prep
WHERE 
    sales < 0 OR sales IS NULL
    OR quantity <= 0 OR quantity IS NULL
    OR ship_date < order_date 
    OR ship_date IS NULL 
    OR order_date IS NULL
    OR order_id IS NULL;
