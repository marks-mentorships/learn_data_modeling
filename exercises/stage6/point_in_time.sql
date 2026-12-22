-- Exercise: look up the version at booking time
--
-- Goal: fct_bookings points at the version of the listing that the guest saw.
--
-- dim_guest, dim_date and dim_listing_history exist already.
--
-- Task:
--   Create the table fct_bookings with one row per booking and the columns
--     booking_id
--     guest_key           -1 when unknown
--     listing_key         the version valid on the day of created_at
--     booked_date_key, check_in_date_key
--     platform, state, nights, amount_vnd
--
-- Check it: press v. Expect 400 rows. The check multiplies nights by the
-- price of the version you picked, and compares it with amount_vnd.

-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
       strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
       b.platform,
       b.state,
       b.nights,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id
JOIN dim_listing_history h ON h.listing_id = b.listing_id;
-- TODO: a booking must match one version, not all of them
