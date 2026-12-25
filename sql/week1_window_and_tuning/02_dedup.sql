-- Latest version of each order; event_id breaks ties
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY updated_at DESC, event_id DESC) AS rn
    FROM raw_orders
)
SELECT * FROM ranked WHERE rn = 1;