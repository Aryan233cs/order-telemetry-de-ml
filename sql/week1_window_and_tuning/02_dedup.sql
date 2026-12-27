-- Latest version of each order; event_id breaks ties
WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY updated_at DESC, event_id DESC
        ) AS rn
    FROM raw_orders
)
SELECT event_id, order_id, user_id, status, amount, created_at, updated_at
FROM ranked
WHERE rn = 1;