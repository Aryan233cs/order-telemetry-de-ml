# Order Telemetry Data Engineering + ML Pipeline

End-to-end e-commerce order pipeline, built to be internship-ready by April 2027.

## Run the seed script
```
psql -d <your_db> -f sql/week1_window_and_tuning/01_seed_raw_orders.sql
```
This drops and recreates `raw_orders`.

## Progress
- [ ] January: SQL tuning, star schema, SCD Type 2
- [ ] February: Python ingestion, Parquet, idempotent loads, tests, Docker
- [ ] March: README polish, S3, Airflow (start applying)
- [ ] April: PySpark basics, revision, mock interviews
