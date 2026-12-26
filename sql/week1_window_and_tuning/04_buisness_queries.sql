WITH gr AS(SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_orders
FROM olist_orders
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-01-01'
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY order_month)
select *,sum(total_orders) over (order by order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as running_total
from gr
;
