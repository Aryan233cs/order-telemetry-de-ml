# Order Telemetry Data Engineering + ML Pipeline

End-to-end e-commerce order pipeline, built to be internship-ready by April 2027.

## Run the seed script
```
psql -U postgres -h localhost -p 5432 -d de_capstone
```
This drops and recreates `raw_orders`.

## Progress
- [ ] January: SQL tuning, star schema, SCD Type 2
- [ ] February: Python ingestion, Parquet, idempotent loads, tests, Docker
- [ ] March: README polish, S3, Airflow (start applying)
- [ ] April: PySpark basics, revision, mock interviews

# Order Telemetry: E-commerce Data Project

SQL foundation for an e-commerce order pipeline, using PostgreSQL and the Olist dataset.
It covers deduplicating raw order events, answering business questions and speeding up slow queries.
Python ingestion, a star schema and Docker are planned next.

## How to run

1. Create a PostgreSQL database named `de_capstone`.
2. Download the Olist dataset from Kaggle and put these files in `data/raw/`:
   `olist_customers_dataset.csv` and `olist_orders_dataset.csv`.
3. From the project folder, run:

```
psql -U postgres -d de_capstone -f sql/week1_window_and_tuning/01_seed_raw_orders.sql
psql -U postgres -d de_capstone -f sql/week1_window_and_tuning/02_dedup.sql
psql -U postgres -d de_capstone -f sql/week1_window_and_tuning/03_olist_tables.sql
psql -U postgres -d de_capstone -f sql/week1_window_and_tuning/04_business_queries.sql
```

`raw_orders` is synthetic data for deduplication practice. The business queries use Olist.

## What I found

- Repeat customer rate: ___%
- State with the highest late delivery rate: AL (___%)
- Average days from first to second order: ___

## Performance fixes

| Query | Before | After |
|---|---|---|
| Orders by `customer_id` | Seq Scan, 1840 buffers, 12.36 ms | Index Scan, 4 buffers, 0.099 ms |
| Canceled orders in 2017 | Seq Scan, 1840 buffers, 11.87 ms | Index Scan, 268 buffers, 0.59 ms |