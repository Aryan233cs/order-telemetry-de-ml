-- 1. Delivery rate by state (at least 500 orders)
SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE o.order_status = 'delivered') AS delivered_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_status = 'delivered') / COUNT(*), 2) AS delivery_rate_pct
FROM olist_orders AS o
JOIN olist_customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 500
ORDER BY delivery_rate_pct DESC;

-- 2. Monthly cancellation rate, 2017
SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_status = 'canceled') / COUNT(*), 2) AS cancellation_rate_pct
FROM olist_orders
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-01-01'
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY order_month;

-- 3. Month-over-month order growth, 2017
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
           COUNT(*) AS total_orders
    FROM olist_orders
    WHERE order_purchase_timestamp >= '2017-01-01'
      AND order_purchase_timestamp < '2018-01-01'
    GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
)
SELECT
    order_month,
    total_orders,
    LAG(total_orders) OVER (ORDER BY order_month) AS prev_month_orders,
    ROUND(100.0 * (total_orders - LAG(total_orders) OVER (ORDER BY order_month))
          / LAG(total_orders) OVER (ORDER BY order_month), 2) AS growth_pct
FROM monthly
ORDER BY order_month;

-- 4. Top 3 cities by orders in each state (ties kept)
WITH city_orders AS (
    SELECT c.customer_state, c.customer_city, COUNT(*) AS total_orders
    FROM olist_orders AS o
    JOIN olist_customers AS c ON c.customer_id = o.customer_id
    GROUP BY c.customer_state, c.customer_city
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY customer_state ORDER BY total_orders DESC) AS city_rank
    FROM city_orders
)
SELECT customer_state, customer_city, total_orders, city_rank
FROM ranked
WHERE city_rank <= 3
ORDER BY customer_state, city_rank, customer_city;

-- 5. Running total of orders, 2017
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
           COUNT(*) AS total_orders
    FROM olist_orders
    WHERE order_purchase_timestamp >= '2017-01-01'
      AND order_purchase_timestamp < '2018-01-01'
    GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
)
SELECT *,
       SUM(total_orders) OVER (ORDER BY order_month
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM monthly
ORDER BY order_month;

-- 6. Repeat customer rate
WITH per_customer AS (
    SELECT c.customer_unique_id, COUNT(o.order_id) AS order_count
    FROM olist_orders AS o
    JOIN olist_customers AS c ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_count > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM per_customer;

-- 7.add repeat rate and never-delivered queries

select count(distinct c.customer_unique_id) as never_delivered_customers
from olist_customers as c
WHERE NOT EXISTS(SELECT 1
FROM olist_orders AS o
JOIN olist_customers as c2 ON c2.customer_id=o.customer_id
WHERE c2.customer_unique_id=c.customer_unique_id
 AND o.order_status='delivered');

 -- 8. Late delivery rate and average delivery days by state
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
        ) / COUNT(*),
        2
    ) AS late_pct,
    ROUND(
        AVG(o.order_delivered_customer_date::date - o.order_purchase_timestamp::date),
        1
    ) AS avg_delivery_days
FROM olist_orders AS o
JOIN olist_customers AS c
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_pct DESC;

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

-- 10. Average days from first to second order (repeat customers)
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