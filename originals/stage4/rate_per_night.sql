-- Exercise: an average that is right
--
-- Goal: what does one night cost on average, per room type, and how many
-- different guests stayed?
--
-- fct_bookings, dim_listing and dim_guest exist already.
--
-- Task:
--   Create the table room_type_rates for bookings with state 'checked_out',
--   with the columns
--     room_type
--     vnd_per_night     total amount divided by total nights
--     guests            how many different known guests stayed
--                       (leave out guest_key -1)
--
-- Check it: press v. Expect 3 rows.

CREATE OR REPLACE TABLE room_type_rates AS
SELECT l.room_type,
       avg(f.amount_vnd / f.nights) AS vnd_per_night,
       count(f.guest_key)           AS guests
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.room_type;
-- TODO: long stays must weigh more than short ones, and one guest counts once
