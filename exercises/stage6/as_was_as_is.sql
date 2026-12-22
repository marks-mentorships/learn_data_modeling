-- Exercise: as it was, as it is
--
-- Goal: revenue by room type, in two versions: the room type at the time of
-- booking, and the room type the listing has today.
--
-- fct_bookings (with listing_key) and dim_listing_history exist already.
--
-- Task:
--   Create the table room_type_revenue for bookings with state 'checked_out',
--   with the columns
--     room_type_when_booked
--     room_type_now
--     revenue_vnd
--   and one row per combination that occurs.
--
-- Check it: press v. The rows add up to 993,750,000.

CREATE OR REPLACE TABLE room_type_revenue AS
SELECT h.room_type       AS room_type_when_booked,
       h.room_type       AS room_type_now,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
WHERE f.state = 'checked_out'
GROUP BY ALL;
-- TODO: room_type_now must come from the current version of the same listing
