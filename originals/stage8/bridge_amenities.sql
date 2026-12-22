-- Exercise: revenue by amenity
--
-- Goal: what do listings with each amenity earn?
--
-- fct_bookings and dim_listing_history exist already. The bridge is
-- app.listing_amenities, with one row per listing and amenity.
--
-- Task:
--   1. Create the table amenity_revenue for bookings with state 'checked_out',
--      with one row per amenity and the columns
--        amenity_name
--        revenue_vnd    revenue of the listings that have the amenity
--   2. Create the table kitchen_or_pool with one row and one column
--        revenue_vnd    revenue of the listings with a kitchen, a pool, or
--                       both, with every booking counted once
--
-- Check it: press v. The rows of the first table add up to more than the total
-- revenue. That is expected: a listing with four amenities is in four rows.

CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h   ON h.listing_key = f.listing_key
JOIN app.listing_amenities x ON x.listing_id = h.listing_id
JOIN app.amenities a         ON a.id = x.amenity_id
WHERE f.state = 'checked_out'
GROUP BY a.amenity_name;

CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(revenue_vnd) AS revenue_vnd
FROM amenity_revenue
WHERE amenity_name IN ('kitchen', 'pool');
-- TODO: a listing with a kitchen AND a pool is counted twice in this second table
