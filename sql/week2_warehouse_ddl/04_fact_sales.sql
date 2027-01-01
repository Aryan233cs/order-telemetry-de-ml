DROP TABLE IF EXISTS fact_sales;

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
SELECT
    i.order_id,
    i.order_item_id,
    TO_CHAR(o.order_purchase_timestamp, 'YYYYMMDD')::INT,
    dc.customer_key,
    dp.product_key,
    ds.seller_key,
    i.price,
    i.freight_value
FROM olist_order_items AS i
JOIN olist_orders AS o     ON o.order_id = i.order_id
JOIN olist_customers AS c  ON c.customer_id = o.customer_id
JOIN dim_customer AS dc    ON dc.customer_unique_id = c.customer_unique_id
JOIN dim_product AS dp     ON dp.product_id = i.product_id
JOIN dim_seller AS ds      ON ds.seller_id = i.seller_id;

SELECT COUNT(*), SUM(price) FROM fact_sales;
SELECT COUNT(*), SUM(price) FROM olist_order_items;