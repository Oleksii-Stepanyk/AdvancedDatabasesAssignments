SELECT 
    product_name, 
    ROUND(SUM(sales), 2) AS total_revenue
FROM silver_orders
GROUP BY product_name
ORDER BY total_revenue DESC
LIMIT 5;

SELECT * FROM gold_sales_region
ORDER BY revenue DESC
LIMIT 1;

WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(order_date, 'yyyy-MM') AS month,
        ROUND(SUM(sales), 2) AS revenue
    FROM silver_orders
    GROUP BY month
)
SELECT 
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS month_over_month_diff
FROM MonthlySales
ORDER BY month;

SELECT 
    date,
    revenue AS daily_revenue,
    ROUND(SUM(revenue) OVER (ORDER BY date), 2) AS cumulative_running_total
FROM gold_sales_daily
ORDER BY date;

WITH ProductRegionSales AS (
    SELECT 
        region,
        product_name,
        ROUND(SUM(sales), 2) AS revenue
    FROM silver_orders
    GROUP BY region, product_name
),
RankedProducts AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (PARTITION BY region ORDER BY revenue DESC) as rank
    FROM ProductRegionSales
)
SELECT 
    region,
    product_name,
    revenue
FROM RankedProducts
WHERE rank = 1;
