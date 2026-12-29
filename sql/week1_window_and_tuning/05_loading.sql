-- 9. New customers by month of first order, 2017
WITH each_customer AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order
    FROM olist_orders AS o
    JOIN olist_customers AS c ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    DATE_TRUNC('month', first_order) AS first_month,
    COUNT(*) AS new_customers
FROM each_customer
WHERE first_order >= '2017-01-01'
  AND first_order < '2018-01-01'
GROUP BY DATE_TRUNC('month', first_order)
ORDER BY first_month;