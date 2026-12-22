-- Exercise: payments, one row per booking
--
-- Goal: app.payments has one row per payment. Build a table with one row per
-- booking, for ALL 400 bookings, also the ones nobody has paid for yet.
--
-- Task:
--   Create the table booking_payments with the columns
--     booking_id
--     payments       how many payment rows the booking has (0 when none)
--     received_vnd   the sum of its payments (0 when none). Refunds are
--                    negative rows, so a plain sum is right.
--
-- Check it: press v. Expect 400 rows that add up to 1,104,665,000.

CREATE OR REPLACE TABLE booking_payments AS
SELECT booking_id,
       count(*)        AS payments,
       sum(amount_vnd) AS received_vnd
FROM app.payments
GROUP BY booking_id;
-- TODO: bookings without a payment are missing
