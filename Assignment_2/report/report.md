# PostgreSQL Performance Analysis and Optimization Report

### **1. Tools Used**

For performance evaluation the next tools were utilized

* **`pg_stat_statements`:** Aggregation of execution statistics.
* **`EXPLAIN (ANALYZE, BUFFERS)`:** Exploration of query execution plan, used to identify problematic parts of query. 
* **`pg_stat_activity` & `pg_locks`:** Monitoring of long-running transactions and blocked/blocking processes.

---

### **2. Problems & Optimizations**

After analyzing query history, there are few heavy SELECT queries visible in plain sight. Here`s what I did to them and why.

1) The problem with next query is leading wildcard in filtering, due to which, B-tree index can't be applied. Instead, we can use GIN index with trigram extension

```sql
SELECT *
FROM customers
WHERE email LIKE '%gmail%';
```

Fix looks like that:
```sql
-- enable trigram extension
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- create index with USING GIN clause
CREATE INDEX idx_customers_email_trgm 
ON customers USING GIN (email gin_trgm_ops);
```

Before:
![email_before](email_before.png)

After:
![email_after](email_after.png)

Diff: Lower buffer usage (347 hits vs 7), seq scan with cost ~600 vs bitmap index scan + bitmap heap scan with total cost 37, execution time 2.1 ms vs 0.03 ms (70x faster)

2) The next query scans through all the orders, while only small part of them is needed. Also, heavy filtering with wildcard is done.

```sql
SELECT *
FROM orders
WHERE delivery_city LIKE '%a%'
  AND status = 'paid';
```

Solution: Partial index on paid customers
```sql
CREATE INDEX idx_orders_paid
ON orders (status)
WHERE status = 'paid';
```

I also tried swapping conditions in where clause, but it seems that PostgreSQL planner does the great job itself by optimizing the filtering before execution.

Before:
![paid_before](paid_before.png)

After:
![paid_after](paid_after.png)

3) Costy hash join and seq scan of orders table. 

```sql
SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS orders_count,
    SUM(o.total_amount) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE c.status = 'active'
GROUP BY c.customer_id, c.full_name
ORDER BY revenue DESC
LIMIT 100;
```

Solution: 
1) Partial index for active customers. (Or partition the table by customer status, which will also work)
2) Adding orders count and total amount as separate columns in customer table
```sql
-- partial index
CREATE INDEX idx_active_customers
ON customers (status)
WHERE status = 'active';

-- add needed columns to customers
ALTER TABLE customers
ADD COLUMN orders_count INT DEFAULT 0,
ADD COLUMN total_revenue NUMERIC(12, 2) DEFAULT 0.00;

-- fill with existing data
UPDATE customers c
SET orders_count = sub.cnt,
    total_revenue = sub.rev
FROM (
    SELECT customer_id, COUNT(*) as cnt, SUM(total_amount) as rev
    FROM orders
    GROUP BY customer_id
) sub
WHERE c.customer_id = sub.customer_id;

-- trigger for auto-update
CREATE OR REPLACE FUNCTION maintain_customer_totals()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE customers
        SET orders_count = orders_count + 1,
            total_revenue = total_revenue + NEW.total_amount
        WHERE customer_id = NEW.customer_id;
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- apply trigger
CREATE TRIGGER trg_update_customer_totals
AFTER INSERT ON orders
FOR EACH ROW EXECUTE FUNCTION maintain_customer_totals();

-- new version of query
EXPLAIN (ANALYSE, BUFFERS)
SELECT customer_id, full_name, orders_count, total_revenue
FROM customers
WHERE status = 'active'
ORDER BY total_revenue DESC
LIMIT 100;
```

Before:
![heavy_join_before_1](heavy_join_before_1.png)
![heavy_join_before_2](heavy_join_before_2.png)

After:
![heavy_join_after](heavy_join_after.png)

4) Filtering big table by a date and grouping by customer id and event time is a huge load

```sql
SELECT
    customer_id,
    event_type,
    COUNT(*) AS events_count,
    MAX(event_time) AS last_event_time
FROM customer_events_wide
WHERE event_time >= NOW() - INTERVAL '180 days'
GROUP BY customer_id, event_type
ORDER BY events_count DESC
LIMIT 200;
```

Solution: Composite index, that covers both where and group by clause
```sql
CREATE INDEX idx_events_time_cust_type 
ON customer_events_wide(event_time, customer_id, event_type);
```

Before:
![wide_before](wide_before.png)

After:
![wide_after](wide_after.png)

5) There is not much to optimize, since there is a full table aggregation.

```sql
SELECT
    p.category,
    COUNT(*) AS items_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;
```

Solution: We can make it as materialized view and setup job or trigger to refresh it once in a while
```sql
-- same but in view
CREATE MATERIALIZED VIEW mv_revenue_by_category AS
SELECT
    p.category,
    COUNT(*) AS items_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category;

-- index for concurrent refresh
CREATE UNIQUE INDEX idx_mv_cat_rev ON mv_revenue_by_category(category);

-- usage
SELECT * FROM mv_revenue_by_category ORDER BY revenue DESC;
```

Before:
![aggregation_before_1](aggregation_before_1.png)
![aggregation_before_2](aggregation_before_2.png)

After:
![aggregation_after](aggregation_after.png)

6) Two joins between three huge tables, after that heavy filtering applied.

```sql
SELECT COUNT(*)
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN customer_events_wide e ON e.customer_id = c.customer_id
WHERE c.status IN ('active', 'inactive')
    AND e.event_time >= NOW() - INTERVAL '90 days';
```

Solution: The same composite index, used to optimize the 4th query
```sql
CREATE INDEX idx_events_time_cust_type 
ON customer_events_wide(event_time, customer_id, event_type);
```

Before:
![cartesian_before_1](cartesian_before_1.png)
![cartesian_before_2](cartesian_before_2.png)

After:
![cartesian_after_1](cartesian_after_1.png)
![cartesian_after_2](cartesian_after_2.png)

---

### **3. Bonus - Deadlock Prevention**

Here we can see process 86827 and 86840 blocking each other - deadlock.

This is caused by inconsistent locking of rows. First transaction locks ID 1, then ID 2, while the second transaction locks vice versa.

![deadlock-1](deadlock-1.png)
![deadlock-2](deadlock-2.png)

PostgreSQL can handle deadlock by itself, so we can force smaller timeout to get out of deadlock faster.
    
```sql
SET deadlock_timeout = '500ms';
```

Alternatively, to fix it completely, we need to fix the queries. The solution is to sort rows by primary keys in ascending order. This ensures, that all transactions are consistent in style and will run one after another.

---

### **4. Performance - Before and After**

Before:
![heavy_queries_before](heavy_queries_before.png)

After:
![heavy_queries_after](heavy_queries_after.png)

| Query / Operation | Pre-Optimization Execution | Post-Optimization Execution | Pre-Optimization Buffer Hit | Post-Optimization Buffer Hit |
| :--- | :--- | :--- | :--- | :--- |
| 1. Email Filtering | 2.109 ms | 0.030 ms | 347 | 7 |
| 2. Paid Orders | 14.953 ms | 4.723 ms | 1234 | 1540 |
| 3. Orders of Active Customers | 23.554 ms | 2.260 ms | 2947 | 440 |
| 4. Popular Events | 66.673 ms | 36.175 ms | 5272 | 259 |
| 5. Revenue by Category | 82.713 ms | 0.019 ms | 2343 | 1 |
| 6. All Events | 44.477 ms | 19.022 ms | 11209 | 1794 |