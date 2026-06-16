-- 1
SELECT 
    DATE_FORMAT(order_date, 'yyyy-MM') AS month,
    ROUND(SUM(sales), 2) AS revenue
FROM silver_orders
GROUP BY month
ORDER BY month;

-- 2
SELECT * FROM gold_sales_category;

-- 3
SELECT * FROM gold_sales_region;