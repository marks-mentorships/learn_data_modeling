-- Exercise: two facts in one report
--
-- Goal: for every listing, its bookings, its revenue and its support tickets.
--
-- fct_bookings and dim_listing exist already. app.tickets has one row per ticket.
--
-- Task:
--   Create the table listing_activity with one row per listing, for all 24
--   listings, and the columns
--     listing_id
--     title
--     bookings      number of bookings, any state (0 when none)
--     booked_vnd    total amount_vnd of those bookings (0 when none)
--     tickets       number of tickets (0 when none)
--
-- Check it: press v. bookings adds up to 400 and tickets to 70.

-- one row per listing
CREATE OR REPLACE TABLE listing_activity AS
SELECT l.listing_id,
       l.title,
       count(f.booking_id)            AS bookings,
       coalesce(sum(f.amount_vnd), 0) AS booked_vnd,
       count(t.id)                    AS tickets
FROM dim_listing l
LEFT JOIN fct_bookings f ON f.listing_id = l.listing_id
LEFT JOIN app.tickets t  ON t.listing_id = l.listing_id
GROUP BY l.listing_id, l.title;
-- TODO: every booking of a listing now meets every ticket of that listing
