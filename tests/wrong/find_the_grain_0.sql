CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES ('countries','country_code'),('listing_hosts','listing_id'),('listing_amenities','listing_id'),
  ('listing_changes','listing_id'),('reviews','booking_id')) AS t (table_name, key_columns);
