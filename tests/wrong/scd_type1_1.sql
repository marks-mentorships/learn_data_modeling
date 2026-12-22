CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd, c.city_name, c.region, co.country_name
FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id JOIN app.countries co USING (country_code);
INSERT INTO dim_listing SELECT * FROM incoming;
