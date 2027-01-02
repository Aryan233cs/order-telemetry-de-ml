-- Rebuild dim_customer with SCD Type 2 history, then rebuild fact_sales
DROP TABLE IF EXISTS fact_sales, dim_customer;

CREATE TABLE dim_customer (
    customer_key       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_unique_id TEXT NOT NULL,
    city               TEXT NOT NULL,
    state              CHAR(2) NOT NULL,
    effective_from     TIMESTAMP NOT NULL,
    effective_to       TIMESTAMP,              -- NULL = still valid
    is_current         BOOLEAN NOT NULL
);

INSERT INTO dim_customer
    (customer_unique_id, city, state, effective_from, effective_to, is_current)
WITH history AS (
    SELECT
        c.customer_unique_id, c.customer_id, c.customer_city, c.customer_state,
        o.order_purchase_timestamp AS ordered_at,
        LAG(c.customer_city)  OVER w AS prev_city,
        LAG(c.customer_state) OVER w AS prev_state
    FROM olist_customers AS c
    JOIN olist_orders AS o ON o.customer_id = c.customer_id
    WINDOW w AS (PARTITION BY c.customer_unique_id
                 ORDER BY o.order_purchase_timestamp, c.customer_id)
),
changes AS (   -- keep the first order and every order where the address changed
    SELECT * FROM history
    WHERE prev_city IS DISTINCT FROM customer_city
       OR prev_state IS DISTINCT FROM customer_state
),
versions AS (
    SELECT *,
           LEAD(ordered_at) OVER (PARTITION BY customer_unique_id
                                  ORDER BY ordered_at, customer_id) AS next_change
    FROM changes
)
SELECT customer_unique_id, customer_city, customer_state,
       ordered_at, next_change, next_change IS NULL
FROM versions;

CREATE UNIQUE INDEX idx_dim_customer_current
ON dim_customer (customer_unique_id) WHERE is_current;

CREATE TABLE fact_sales (
    order_id      TEXT NOT NULL,
    order_item_id INT NOT NULL,
    date_key      INT NOT NULL REFERENCES dim_date,
    customer_key  INT NOT NULL REFERENCES dim_customer,
    product_key   INT NOT NULL REFERENCES dim_product,
    seller_key    INT NOT NULL REFERENCES dim_seller,
    price         NUMERIC(10, 2) NOT NULL,
    freight_value NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);

INSERT INTO fact_sales
SELECT i.order_id, i.order_item_id,
       TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')::INT,
       dc.customer_key, dp.product_key, ds.seller_key, i.price, i.freight_value
FROM olist_order_items AS i
JOIN olist_orders AS o    ON o.order_id = i.order_id
JOIN olist_customers AS c ON c.customer_id = o.customer_id
JOIN dim_customer AS dc
  ON dc.customer_unique_id = c.customer_unique_id
 AND o.order_purchase_timestamp >= dc.effective_from
 AND (o.order_purchase_timestamp < dc.effective_to OR dc.effective_to IS NULL)
JOIN dim_product AS dp    ON dp.product_id = i.product_id
JOIN dim_seller AS ds     ON ds.seller_id = i.seller_id;

SELECT COUNT(*), SUM(price) FROM fact_sales;
SELECT COUNT(*), SUM(price) FROM olist_order_items;
SELECT COUNT(*) AS versions, COUNT(*) FILTER (WHERE is_current) AS people FROM dim_customer;