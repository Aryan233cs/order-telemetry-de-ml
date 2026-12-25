-- Seeds raw_orders: a messy ingestion table for deduplication practice.
SET TIME ZONE 'UTC';

DROP TABLE IF EXISTS raw_orders;

CREATE TABLE raw_orders (
    event_id    BIGINT PRIMARY KEY,
    order_id    TEXT NOT NULL,
    user_id     TEXT NOT NULL,
    status      TEXT NOT NULL,
    amount      NUMERIC(12, 2) NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL,
    updated_at  TIMESTAMPTZ NOT NULL
);

-- Hand-written edge cases
INSERT INTO raw_orders (event_id, order_id, user_id, status, amount, created_at, updated_at) VALUES
(101, 'ORD-1', 'U-10', 'PENDING',   500.00,  '2026-12-01 10:00:00', '2026-12-01 10:00:05'),
(102, 'ORD-1', 'U-10', 'COMPLETED', 500.00,  '2026-12-01 10:00:00', '2026-12-01 10:02:10'),
(103, 'ORD-2', 'U-10', 'COMPLETED', 1200.00, '2026-12-01 11:00:00', '2026-12-01 11:00:15'),
(104, 'ORD-2', 'U-10', 'COMPLETED', 1200.00, '2026-12-01 11:00:00', '2026-12-01 11:00:15'),
(105, 'ORD-3', 'U-10', 'CANCELLED', 300.00,  '2026-12-01 12:00:00', '2026-12-01 12:05:00'),
(106, 'ORD-4', 'U-20', 'COMPLETED', 800.00,  '2026-12-01 09:30:00', '2026-12-01 09:31:00'),
(107, 'ORD-5', 'U-20', 'COMPLETED', 400.00,  '2026-12-01 09:30:00', '2026-12-01 09:35:00');

-- Same seed, same data on every run
SELECT setseed(0.42);

-- One row per generated order (IDs start at 1001, so no clash with the rows above)
CREATE TEMP TABLE gen_orders AS
SELECT
    1000 + gs AS n,
    'U-' || (floor(random() * 5000) + 1)::INT AS user_id,
    round((random() * 4950 + 50)::NUMERIC, 2) AS amount,
    TIMESTAMPTZ '2026-12-01 00:00:00' + floor(random() * 86400)::INT * INTERVAL '1 second' AS created_at,
    (ARRAY['PENDING', 'COMPLETED', 'CANCELLED'])[floor(random() * 3)::INT + 1] AS final_status,
    (floor(random() * 3600)::INT + 60) * INTERVAL '1 second' AS delay
FROM generate_series(1, 100000) AS gs;  -- raise for index benchmarks

-- Every order starts PENDING; some later move to COMPLETED or CANCELLED
INSERT INTO raw_orders
SELECT n * 10 + 1, 'ORD-' || n, user_id, 'PENDING', amount, created_at, created_at
FROM gen_orders
UNION ALL
SELECT n * 10 + 2, 'ORD-' || n, user_id, final_status, amount, created_at, created_at + delay
FROM gen_orders
WHERE final_status <> 'PENDING';

-- About 5% of events are delivered twice
INSERT INTO raw_orders
SELECT event_id + 1000000000, order_id, user_id, status, amount, created_at, updated_at
FROM raw_orders
WHERE event_id > 1000 AND random() < 0.05;

DROP TABLE gen_orders;
