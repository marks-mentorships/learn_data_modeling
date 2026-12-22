-- Exercise: build a history table
--
-- Goal: one row for every version of every listing.
--
-- app.listing_changes has one row each time a listing got a new room type or
-- price, starting with the day it was created.
--
-- Task:
--   Create the table dim_listing_history with the columns
--     listing_key         1, 2, 3, ... in the order of listing_id, valid_from
--     listing_id
--     title, city_name, region     from app.listings and app.cities
--     room_type
--     nightly_price_vnd
--     valid_from          the day this version started
--     valid_to            the day the next version started,
--                         or DATE '9999-12-31' for the latest version
--     is_current          true for the latest version
--
-- Tip: lead(x, 1, y) OVER (...) returns y when there is no next row.
--
-- Check it: press v. Expect 40 rows, 24 of them current.

-- one row per listing and version
CREATE OR REPLACE TABLE dim_listing_history AS
SELECT c.listing_id,
       l.title,
       ci.city_name,
       ci.region,
       c.room_type,
       c.nightly_price_vnd,
       c.changed_on AS valid_from
FROM app.listing_changes c
JOIN app.listings l ON l.id = c.listing_id
JOIN app.cities ci  ON ci.id = l.city_id;
-- TODO: add listing_key, valid_to and is_current
