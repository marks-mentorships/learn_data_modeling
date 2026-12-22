-- Exercise: two facts, one report
--
-- Goal: which city needs the most support, for its number of bookings?
--
-- fct_bookings, fct_tickets, dim_listing_history and dim_date exist already.
--
-- Task:
--   Create the table city_support for 2020, with one row per city and month in
--   which there was a booking or a ticket, and the columns
--     city_name
--     month                  1 to 6. Bookings count in the month of booking,
--                            tickets in the month they were opened.
--     bookings               any state (0 when none)
--     tickets                (0 when none)
--     tickets_per_booking    tickets divided by bookings, NULL when there
--                            were no bookings. You may round it to 2
--                            decimals.
--
-- Check it: press v. bookings adds up to 358 and tickets to 65.

CREATE OR REPLACE TABLE city_support AS
WITH b AS (
  SELECT l.city_name, d.month, count(*) AS bookings
  FROM fct_bookings f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  JOIN dim_date d            ON d.date_key = f.booked_date_key
  WHERE d.year = 2020
  GROUP BY ALL
)
SELECT city_name, month, bookings
FROM b;
-- TODO: summarize fct_tickets in the same way, then join the two results
