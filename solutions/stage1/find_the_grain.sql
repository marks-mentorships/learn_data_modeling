CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES
  ('countries',         'country_code'),
  ('listing_hosts',     'listing_id, host_id'),
  ('listing_amenities', 'listing_id, amenity_id'),
  ('listing_changes',   'listing_id, changed_on'),
  ('reviews',           'booking_id')
) AS t (table_name, key_columns);
