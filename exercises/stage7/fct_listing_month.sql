-- Exercise: build a monthly snapshot
--
-- Goal: how full was each listing in each month, and how many reviews did it
-- have by the end of the month?
--
-- dim_listing, dim_date and booking_nights (one row per booked night, from
-- Stage 1) exist already.
--
-- Task:
--   Create the table fct_listing_month with one row per listing and month,
--   for all 24 listings and the months January to June 2020, with the columns
--     month_start       DATE, such as 2020-03-01
--     listing_id
--     nights_booked     rows of booking_nights in that month (0 when none)
--     reviews_to_date   reviews of this listing written before the next month
--                       starts, from all earlier months too (0 when none)
--
-- Tip: app.reviews has a booking_id. app.bookings turns it into a listing_id.
--
-- Check it: press v. Expect 144 rows (24 x 6).

-- one row per listing and month
CREATE OR REPLACE TABLE fct_listing_month AS
SELECT date_trunc('month', night)::DATE AS month_start,
       listing_id,
       count(*) AS nights_booked
FROM booking_nights
WHERE night >= DATE '2020-01-01' AND night < DATE '2020-07-01'
GROUP BY ALL;
-- TODO: months without a booking are missing, and so is reviews_to_date
