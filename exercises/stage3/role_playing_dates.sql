-- Exercise: one date table, two roles
--
-- Goal: for each month of 2020 in which people booked, how many of the
-- bookings start on a weekend?
--
-- fct_bookings and dim_date exist already.
--
-- Task:
--   Create the table weekend_starts for bookings made in 2020 that are not
--   cancelled, with the columns
--     booked_month        1 to 6, from the day of booking
--     starts_on_weekend   true or false, from the day of check-in
--     bookings            number of bookings
--
-- Check it: press v. Expect 12 rows.

CREATE OR REPLACE TABLE weekend_starts AS
SELECT d.month      AS booked_month,
       d.is_weekend AS starts_on_weekend,
       count(*)     AS bookings
FROM fct_bookings f
JOIN dim_date d ON d.date_key = f.booked_date_key
WHERE d.year = 2020
  AND f.state <> 'cancelled'
GROUP BY d.month, d.is_weekend;
-- TODO: the weekend flag must come from the check-in date
