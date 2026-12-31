WITH tot AS(SELECT c.customer_state,c.customer_city,count(*) AS total_orders
FROM olist_orders AS o
JOIN olist_customers AS c ON c.customer_id = o.customer_id
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-01-01'
GROUP BY c.customer_city,c.customer_state),
ranked as(SELECT *,dense_rank() OVER (PARTITION BY customer_state ORDER BY total_orders DESC) AS city_rank
from tot)
SELECT *
from ranked
WHERE city_rank<=3
ORDER BY customer_state,city_rank ASC;