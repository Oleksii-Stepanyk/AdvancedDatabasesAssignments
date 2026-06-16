CREATE OR REPLACE TABLE gold_sales_daily AS
SELECT 
    order_date AS date, 
    ROUND(SUM(sales), 2) AS revenue
FROM silver_orders
GROUP BY order_date
ORDER BY date;

CREATE OR REPLACE TABLE gold_sales_region AS
SELECT 
    region, 
    ROUND(SUM(sales), 2) AS revenue
FROM silver_orders
GROUP BY region
ORDER BY revenue DESC;

CREATE OR REPLACE TABLE gold_sales_category AS
SELECT 
    category, 
    ROUND(SUM(sales), 2) AS revenue
FROM silver_orders
GROUP BY category
ORDER BY revenue DESC;

CREATE OR REPLACE TABLE gold_customer_metrics AS
SELECT 
    customer_name AS customer, 
    ROUND(SUM(sales), 2) AS revenue,
    COUNT(DISTINCT order_id) AS orders
FROM silver_orders
GROUP BY customer_name
ORDER BY revenue DESC;
