-- Exercise: fix a report that counts twice
--
-- Goal: per platform, how much was booked and how much money came in?
--
-- fct_bookings and dim_date exist already. app.payments has one row per payment.
--
-- Task:
--   The query below runs, but booked_vnd is wrong: a booking with two payments
--   is counted twice, and a booking with none is missing.
--   Fix it. Create the table platform_money for bookings that are not
--   cancelled, with the columns
--     platform
--     booked_vnd     total amount_vnd of the bookings
--     received_vnd   total of their payments
--
-- Check it: press v. booked_vnd adds up to 1,128,850,000.

CREATE OR REPLACE TABLE platform_money AS
SELECT f.platform,
       sum(f.amount_vnd) AS booked_vnd,
       sum(p.amount_vnd) AS received_vnd
FROM fct_bookings f
JOIN app.payments p ON p.booking_id = f.booking_id
WHERE f.state <> 'cancelled'
GROUP BY f.platform;
