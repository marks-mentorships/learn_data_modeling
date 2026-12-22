-- Exercise: load one day of changes
--
-- Goal: it is 2020-07-01. Bring the new export into dim_listing_history and
-- keep the history.
--
-- dim_listing_history (40 rows) exists already.
--
-- Task:
--   1. Close: for current rows whose room_type or nightly_price_vnd differs
--      from incoming, set valid_to = DATE '2020-07-01' and is_current = false.
--   2. Insert: for each listing in incoming that has no current row, add one with
--        listing_key   higher than every existing key, no duplicates
--        valid_from    DATE '2020-07-01'
--        valid_to      DATE '9999-12-31'
--        is_current    true
--   Do not touch other rows. Listing 24 is no longer in the export: leave its
--   row as it is. The check runs your file twice.
--
-- Check it: press v. Expect 44 rows: 3 changed listings and 1 new one.

-- the export of 2020-07-01, with the names used in dim_listing_history
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd
FROM app.listings_20200701 l
JOIN app.cities c ON c.id = l.city_id;

-- TODO 1: UPDATE dim_listing_history ...

-- TODO 2: INSERT INTO dim_listing_history ...
