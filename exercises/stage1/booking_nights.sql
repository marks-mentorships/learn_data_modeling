-- Exercise: bookings, one row per night
--
-- Goal: "how full was each listing in March?" needs one row per night, not one
-- row per booking.
--
-- Task:
--   Create the table booking_nights with one row per booking and night, for
--   bookings that are not cancelled, and the columns
--     booking_id
--     listing_id
--     night        the date of the night. The first night is check_in.
--                  A booking of 3 nights has 3 rows.
--     amount_vnd   the part of the booking's amount that belongs to this night
--                  (split it equally)
--
-- Tip: unnest(range(3)) in the SELECT list makes three rows: 0, 1, 2.
--      DATE '2020-01-13' + 1 is DATE '2020-01-14'. unnest gives a BIGINT, so
--      cast it first: check_in + n::INTEGER.
--
-- Check it: press v. Expect 969 rows that add up to 1,128,850,000.

CREATE OR REPLACE TABLE booking_nights AS
SELECT id         AS booking_id,
       listing_id,
       check_in   AS night,
       amount_vnd
FROM app.bookings
WHERE state <> 'cancelled';
-- TODO: this is still one row per booking
