CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd,
       c.city_name, c.region, co.country_name
FROM app.listings_20200701 l
JOIN app.cities c     ON c.id = l.city_id
JOIN app.countries co ON co.country_code = c.country_code;

UPDATE dim_listing
SET room_type         = incoming.room_type,
    nightly_price_vnd = incoming.nightly_price_vnd
FROM incoming
WHERE incoming.listing_id = dim_listing.listing_id;

INSERT INTO dim_listing
SELECT listing_id, title, room_type, nightly_price_vnd, city_name, region, country_name
FROM incoming
WHERE listing_id NOT IN (SELECT listing_id FROM dim_listing);
