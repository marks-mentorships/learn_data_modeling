-- Exercise: build dim_listing
--
-- Goal: everything a report needs to know about a listing, in one row.
--
-- Task:
--   Create the table dim_listing with one row per listing and the columns
--     listing_id          app.listings.id
--     title
--     room_type
--     nightly_price_vnd
--     city_name           from app.cities
--     region              from app.cities
--     country_name        from app.countries
--
-- Check it: press v. Expect 24 rows.

-- one row per listing
CREATE OR REPLACE TABLE dim_listing AS
SELECT id AS listing_id,
       title,
       room_type,
       nightly_price_vnd
FROM app.listings;
-- TODO: add the city, the region and the country
