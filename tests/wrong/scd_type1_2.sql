CREATE OR REPLACE VIEW incoming AS SELECT * FROM app.listings_20200701;
UPDATE dim_listing SET room_type = i.room_type, nightly_price_vnd = i.nightly_price_vnd FROM incoming i WHERE i.id = dim_listing.listing_id;
