CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- create index with USING GIN clause
CREATE INDEX idx_customers_email_trgm
ON customers USING GIN (email gin_trgm_ops);

CREATE INDEX idx_orders_paid
ON orders (status)
WHERE status = 'paid';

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

CREATE INDEX idx_events_time_cust_type
ON customer_events_wide(event_time, customer_id, event_type);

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
-- SELECT * FROM mv_revenue_by_category ORDER BY revenue DESC;