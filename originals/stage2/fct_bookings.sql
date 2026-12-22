-- Exercise: build fct_bookings
--
-- Goal: the fact table in the middle of the star.
--
-- Task:
--   Create the table fct_bookings with one row per booking, in every state,
--   and the columns
--     booking_id    app.bookings.id
--     guest_id      app.bookings.user_id
--     listing_id
--     booked_on     the DATE part of created_at
--     check_in_on   app.bookings.check_in
--     platform
--     state
--     nights
--     guests        adults + children + babies
--     amount_vnd
--
--   Keep bookings whose user_id is empty or belongs to a deleted account.
--   Stage 3 gives them a proper home.
--
-- Tip: value::DATE turns a timestamp into a date and drops the time of day.
--
-- Check it: press v. Expect 400 rows that add up to 1,306,100,000.

-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       u.id AS guest_id,
       b.listing_id,
       b.amount_vnd
FROM app.bookings b
JOIN app.users u ON u.id = b.user_id;
-- TODO: some bookings are gone, and columns are missing
