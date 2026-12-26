
with monthly as(SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_status = 'canceled') / COUNT(*),
        2
    ) AS cancellation_rate_pct
FROM olist_orders
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-01-01'
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY order_month)
select *,lag(total_orders) over (order by order_month) as prev_month_order,round(100.0*(total_orders-lag(total_orders) over (order by order_month))/lag(total_orders) over (order by order_month),2) as growth_pct
from monthly;