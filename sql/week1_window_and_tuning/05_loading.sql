EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist_orders
WHERE
   order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2018-01-01';