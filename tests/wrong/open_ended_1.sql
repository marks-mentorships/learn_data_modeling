CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT id AS listing_id, room_type, nightly_price_vnd FROM app.listings;
