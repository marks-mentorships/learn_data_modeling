-- Exercise: build dim_date
--
-- Goal: one row for every day of 2019 and 2020.
--
-- Task:
--   Create the table dim_date with the columns
--     date_key     a number such as 20200104
--     full_date    DATE
--     year         2020
--     quarter      1 to 4
--     month        1 to 12
--     month_name   'January'
--     day_name     'Saturday'
--     is_weekend   true on Saturday and Sunday
--   from 2019-01-01 up to and including 2020-12-31.
--
-- Tip: year(), quarter(), month(), monthname(), dayname() and isodow() all take a date.
--
-- Check it: press v. Expect 731 rows (2020 was a leap year).

-- one row per day
CREATE OR REPLACE TABLE dim_date AS
WITH days AS (
  SELECT d::DATE AS full_date
  FROM range(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY) AS t (d)
)
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key,
       full_date
FROM days;
-- TODO: one day is missing, and so are six columns
