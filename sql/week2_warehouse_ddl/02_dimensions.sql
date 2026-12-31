DROP TABLE IF EXISTS dim_seller;

CREATE TABLE dim_seller (
    seller_key   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id    TEXT NOT NULL UNIQUE,
    seller_city  TEXT NOT NULL,
    seller_state CHAR(2) NOT NULL
);

INSERT INTO dim_seller (seller_id, seller_city, seller_state)
SELECT seller_id, seller_city, seller_state
FROM olist_sellers;

DROP TABLE IF EXISTS dim_product;

CREATE TABLE dim_product (
    product_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id  TEXT NOT NULL UNIQUE,
    category    TEXT NOT NULL,
    weight_g    INT
);

INSERT INTO dim_product (product_id, category, weight_g)
SELECT
    product_id,
    COALESCE(product_category_name, 'unknown'),
    product_weight_g
FROM olist_products;

SELECT COUNT(*) FROM dim_seller;
SELECT COUNT(*) FROM dim_product;


DROP TABLE IF EXISTS dim_customer;

CREATE TABLE dim_customer (
    customer_key       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_unique_id TEXT NOT NULL,
    city               TEXT NOT NULL,
    state              CHAR(2) NOT NULL
);

INSERT INTO dim_customer (customer_unique_id, city, state)
WITH ranked AS (
    SELECT
        c.customer_unique_id,
        c.customer_city,
        c.customer_state,
       ROW_NUMBER() OVER (
    PARTITION BY c.customer_unique_id
    ORDER BY o.order_purchase_timestamp DESC, c.customer_id
) AS rn
    FROM olist_customers AS c
    JOIN olist_orders AS o ON o.customer_id = c.customer_id
)
SELECT customer_unique_id, customer_city, customer_state
FROM ranked
WHERE rn = 1;

SELECT COUNT(*) FROM dim_customer;