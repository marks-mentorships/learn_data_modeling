-- Exercise: type 1, overwrite and add
--
-- Goal: it is 2020-07-01. A new export of the listings arrived. Update
-- dim_listing so that it shows the new values, and add the new listing.
--
-- dim_listing (24 rows, one per listing) exists already.
--
-- Task:
--   1. UPDATE dim_listing: set room_type and nightly_price_vnd to the values
--      in the view incoming, for every listing that is in both.
--   2. INSERT the listings that are in incoming but not in dim_listing.
--   Listing 24 is no longer in the export. Keep its row: old bookings and
--   reports may need it. So do not rebuild the table from the export.
--   The check runs your file twice. The second run must change nothing.
--
-- Check it: press v. Expect 25 rows.

-- the new export, already in the shape of dim_listing
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd,
       c.city_name, c.region, co.country_name
FROM app.listings_20200701 l
JOIN app.cities c     ON c.id = l.city_id
JOIN app.countries co ON co.country_code = c.country_code;

-- TODO 1: UPDATE dim_listing ... FROM incoming ...

-- TODO 2: INSERT INTO dim_listing SELECT ... FROM incoming ...
