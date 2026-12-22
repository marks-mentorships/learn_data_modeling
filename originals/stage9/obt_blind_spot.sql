-- Exercise: what the big table cannot see
--
-- Goal: how many listings do we have in each city, and how many of them were
-- never booked?
--
-- fct_bookings, dim_listing_history and obt_bookings exist already.
-- obt_bookings has only bookings, so a listing with none is not in it.
--
-- Task:
--   Create the table listings_per_city with one row per city and the columns
--     city_name
--     listings        listings in the city
--     never_booked    listings without a single booking, in any state
--
-- Check it: press v. listings adds up to 24.

CREATE OR REPLACE TABLE listings_per_city AS
SELECT l.city_name,
       count(DISTINCT l.listing_id) AS listings,
       0 AS never_booked
FROM fct_bookings f
JOIN dim_listing_history l ON l.listing_key = f.listing_key
GROUP BY l.city_name;
-- TODO: start from the dimension
