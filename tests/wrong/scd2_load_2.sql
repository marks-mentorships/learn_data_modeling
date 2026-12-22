CREATE OR REPLACE VIEW incoming AS SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id WHERE l.id <= 24;
UPDATE dim_listing_history AS h SET valid_to = DATE '2020-07-01', is_current = false FROM incoming i WHERE i.listing_id = h.listing_id AND h.is_current AND (i.room_type <> h.room_type OR i.nightly_price_vnd <> h.nightly_price_vnd);
INSERT INTO dim_listing_history SELECT (SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (), listing_id, title, city_name, region, room_type, nightly_price_vnd, DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i WHERE NOT EXISTS (SELECT 1 FROM dim_listing_history h WHERE h.listing_id = i.listing_id AND h.is_current);
