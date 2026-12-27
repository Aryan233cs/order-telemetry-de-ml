# Week 1: SQL Optimization & Query Tuning Notes

## Top 5 SQL Patterns
- Pending

## Bugs & Edge Cases Fixed
- Pending

## Benchmark Results (Before vs. After)
- Pending

## Fix 1: missing index on a foreign key

Query: look up orders by customer_id (99,441 rows)

| | Before | After |
|---|---|---|
| Scan | Seq Scan | Index Scan |
| Buffers | 1840 | ___ |
| Time | 12.36 ms | ___ ms |

Fix: CREATE INDEX idx_olist_orders_customer_id ON olist_orders (customer_id);

Why: PostgreSQL indexes primary keys automatically, but not foreign keys.

Before: PostgreSQL had no idea where that customer's order was, so it checked all 99,441 rows one by one (Seq Scan).

When you ran CREATE INDEX: it read every customer_id, sorted them, and saved each with a pointer to its row, in a tree structure called a B-tree:

customer_id (sorted)  →  where the row is
000a...               →  page 512, row 7
9ef4...               →  page 1,  row 3
ffff...               →  page 901, row 12

Now: it walks down the tree to your ID and jumps straight to that row. That's 3 pages for the index and table together on the way, plus 1 more, 4 in total.

	Before	After
Buffers	1,840	4
Time	12.36 ms	0.099 ms

Fix 2
Your experiment

Create an index on the purchase time:
sql
CREATE INDEX idx_olist_orders_purchase_ts
ON olist_orders (order_purchase_timestamp);
Run query A:
sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist_orders
WHERE DATE_TRUNC('month', order_purchase_timestamp) = '2017-11-01';
Run query B:
sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist_orders
WHERE order_purchase_timestamp >= '2017-11-01'
  AND order_purchase_timestamp < '2017-12-01';

Both return the same rows. Run each two or three times, then paste the plans.

You may see Bitmap Heap Scan in one. It means PostgreSQL used the index to find the matching pages, then read each of those pages once.

## Fix 3: composite index

Query: canceled orders in 2017 (265 rows)
Index: (order_status, order_purchase_timestamp), equality column first, range column second
Before: Seq Scan, 1840 buffers, 11.87 ms
After: Index Scan, 268 buffers, 0.59 ms

Note: a date-only query returning 45% of rows still used a Seq Scan.