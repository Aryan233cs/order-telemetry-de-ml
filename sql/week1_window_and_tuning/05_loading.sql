
WITH joini AS(SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    c.customer_city
FROM olist_orders AS o
JOIN olist_customers AS c
    ON c.customer_id = o.customer_id
    GROUP BY c.customer_state,c.customer_city),
ranking AS(
    SELECT *,dense_rank() over (PARTITION BY customer_state ORDER BY total_orders DESC) as rankc
    FROM joini
)
SELECT *
FROM ranking
WHERE rankc<4
ORDER BY customer_state,rankc,customer_city;

