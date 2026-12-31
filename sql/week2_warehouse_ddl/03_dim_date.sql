DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_date (
    date_key   INT PRIMARY KEY,        -- e.g. 20171124
    full_date  DATE NOT NULL UNIQUE,
    year       INT NOT NULL,
    quarter    INT NOT NULL,
    month      INT NOT NULL,
    day_name   TEXT NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

INSERT INTO dim_date
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT,
    d::DATE,
    EXTRACT(YEAR FROM d),
    EXTRACT(QUARTER FROM d),
    EXTRACT(MONTH FROM d),
    TO_CHAR(d, 'FMDay'),
    EXTRACT(ISODOW FROM d) IN (6, 7)
FROM generate_series(DATE '2016-01-01', DATE '2018-12-31', INTERVAL '1 day') AS d;

SELECT COUNT(*) FROM dim_date;