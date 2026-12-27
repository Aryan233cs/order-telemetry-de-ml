
select count(distinct c.customer_unique_id) as never_delivered_customers
from olist_customers as c
WHERE NOT EXISTS(SELECT 1
FROM olist_orders AS o
JOIN olist_customers as c2 ON c2.customer_id=o.customer_id
WHERE c2.customer_unique_id=c.customer_unique_id
 AND o.order_status='delivered');