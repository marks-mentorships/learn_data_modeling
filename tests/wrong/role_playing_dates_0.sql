CREATE OR REPLACE TABLE weekend_starts AS
SELECT d.month AS booked_month, d.is_weekend AS starts_on_weekend, count(*) AS bookings
FROM fct_bookings f JOIN dim_date d ON d.date_key = f.check_in_date_key
WHERE d.year = 2020 AND f.state <> 'cancelled' GROUP BY ALL;
