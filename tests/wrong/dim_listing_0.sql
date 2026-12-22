CREATE OR REPLACE TABLE dim_listing AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd, c.city_name, c.region, co.country_name
FROM app.listings l JOIN app.listing_hosts h ON h.listing_id = l.id
JOIN app.cities c ON c.id = l.city_id JOIN app.countries co USING (country_code);
