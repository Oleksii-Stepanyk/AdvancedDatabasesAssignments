EXPLAIN
SELECT /*+ MERGE(g) */ s.order_id, s.product_name, g.revenue
FROM silver_orders s
JOIN gold_sales_region g
  ON s.region = g.region
ORDER BY revenue DESC
LIMIT 10;

EXPLAIN
SELECT /*+ BROADCAST(g) */ s.order_id, s.product_name, g.revenue
FROM silver_orders s
JOIN gold_sales_region g
  ON s.region = g.region
ORDER BY revenue DESC
LIMIT 10;
