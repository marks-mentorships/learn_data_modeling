-- Exercise: look up keys while loading the fact
--
-- Goal: fct_bookings points at dim_guest with guest_key, and every booking
-- finds a guest, even if the guest is unknown.
--
-- Your new dim_guest and dim_listing exist already.
--
-- Task:
--   Create the table fct_bookings with one row per booking and the columns
--     booking_id
--     guest_key           from dim_guest; -1 when there is no match
--     listing_id
--     booked_date_key     the booking day as a number, such as 20200104
--     check_in_date_key   the check_in day in the same form
--     platform, state, nights, amount_vnd
--     guests              adults + children + babies
--
-- Tip: strftime(d, '%Y%m%d')::INTEGER turns a date into a number like 20200104.
--
-- Check it: press v. Expect 400 rows, 24 of them with guest_key -1.

-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       g.guest_key,
       b.listing_id,
       b.platform,
       b.state,
       b.nights,
       b.adults + b.children + b.babies AS guests,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id;
-- TODO: no NULL in guest_key, and add the two date keys
