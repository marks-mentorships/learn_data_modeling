-- one row per day
CREATE OR REPLACE TABLE dim_date AS
WITH days AS (
  SELECT d::DATE AS full_date
  FROM generate_series(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY) AS t (d)
)
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key,
       full_date,
       year(full_date)            AS year,
       quarter(full_date)         AS quarter,
       month(full_date)           AS month,
       monthname(full_date)       AS month_name,
       dayname(full_date)         AS day_name,
       isodow(full_date) IN (6, 7) AS is_weekend
FROM days;
