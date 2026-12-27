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