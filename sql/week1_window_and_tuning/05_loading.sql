SELECT c.customer_state,
count(*) AS delivered_orders,round(
   100.0*count(*) filter (
      where o.order_delivered_customer_date::date >o.order_estimated_delivery_date::date)
      /count(*),2
   ) as late_pct
   round(
      avg(o.order_delivered_customer_date::date-o.order_purchase_timestamp::date),
      1
   ) as avg_delivery_days
from olist_orders AS o
JOIN olist_customers AS c
    ON c.customer_id = o.customer_id
WHERE o.order_status='delivered' AND o.order_delivered_customer_date is NOT NULL
GROUP BY c.customer_state
ORDER BY late_pct;
