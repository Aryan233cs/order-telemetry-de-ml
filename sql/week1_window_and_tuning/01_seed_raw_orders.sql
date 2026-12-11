DROP TABLE IF EXISTS raw_orders;

CREATE TABLE raw_orders (
    event_id    BIGINT PRIMARY KEY,
    order_id    TEXT NOT NULL,
    user_id     TEXT NOT NULL,
    status      TEXT NOT NULL,
    amount      NUMERIC(12, 2) NOT NULL,
    created_at  TIMESTAMP NOT NULL,
    updated_at  TIMESTAMP NOT NULL
);

INSERT INTO raw_orders (event_id, order_id, user_id, status, amount, created_at, updated_at) VALUES
(101, 'ORD-1', 'U-10', 'PENDING',   500.00,  '2026-12-01 10:00:00', '2026-12-01 10:00:05'),
(102, 'ORD-1', 'U-10', 'COMPLETED', 500.00,  '2026-12-01 10:00:00', '2026-12-01 10:02:10'),
(103, 'ORD-2', 'U-10', 'COMPLETED', 1200.00, '2026-12-01 11:00:00', '2026-12-01 11:00:15'),
(104, 'ORD-2', 'U-10', 'COMPLETED', 1200.00, '2026-12-01 11:00:00', '2026-12-01 11:00:15'),
(105, 'ORD-3', 'U-10', 'CANCELLED', 300.00,  '2026-12-01 12:00:00', '2026-12-01 12:05:00'),
(106, 'ORD-4', 'U-20', 'COMPLETED', 800.00,  '2026-12-01 09:30:00', '2026-12-01 09:31:00'),
(107, 'ORD-5', 'U-20', 'COMPLETED', 400.00,  '2026-12-01 09:30:00', '2026-12-01 09:35:00');

INSERT INTO raw_orders (event_id, order_id, user_id, status, amount, created_at, updated_at)
SELECT
    1000 + gs AS event_id,
    'ORD-' || (
        CASE
            WHEN random() < 0.15 THEN floor(random() * 72000 + 1)::INT
            ELSE gs
        END
    )::TEXT AS order_id,
    'U-' || (floor(random() * 5000 + 1))::INT::TEXT AS user_id,
    (ARRAY['PENDING', 'COMPLETED', 'CANCELLED'])[floor(random() * 3 + 1)::INT] AS status,
    round((random() * 4950 + 50)::NUMERIC, 2) AS amount,
    TIMESTAMP '2026-12-01 00:00:00' + (floor(random() * 86400)::INT || ' seconds')::INTERVAL AS created_at,
    TIMESTAMP '2026-12-01 00:00:00' + (floor(random() * 86400)::INT || ' seconds')::INTERVAL AS updated_at
FROM generate_series(1, 100000) AS gs;
