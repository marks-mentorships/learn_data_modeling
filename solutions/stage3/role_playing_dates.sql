CREATE OR REPLACE TABLE weekend_starts AS
SELECT booked.month        AS booked_month,
       check_in.is_weekend AS starts_on_weekend,
       count(*)            AS bookings
FROM fct_bookings f
JOIN dim_date AS booked   ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key
WHERE booked.year = 2020
  AND f.state <> 'cancelled'
GROUP BY booked.month, check_in.is_weekend;
