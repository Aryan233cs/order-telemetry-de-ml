WITH ordered AS(SELECT
c.customer_unique_id,o.order_purchase_timestamp,row_number() OVER (PARTITION BY c.customer_unique_id ORDER BY order_purchase_timestamp ) AS order_no,
lead(o.order_purchase_timestamp) OVER (PARTITION BY c.customer_unique_id ORDER BY order_purchase_timestamp ) AS next_date
FROM olist_orders AS o
JOIN olist_customers as c ON c.customer_id = o.customer_id
)
SELECT count(*) AS repeat_customer,
round(avg(next_date::date-order_purchase_timestamp::date),1) as avg_dayto_second
from ordered
WHERE order_no=1
AND next_date IS NOT NULL;