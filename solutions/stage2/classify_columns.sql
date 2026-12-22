CREATE OR REPLACE TABLE column_roles AS
SELECT * FROM (VALUES
  ('bookings.amount_vnd',        'measure'),
  ('bookings.nights',            'measure'),
  ('bookings.adults',            'measure'),
  ('bookings.user_id',           'key'),
  ('bookings.listing_id',        'key'),
  ('listings.room_type',         'attribute'),
  ('listings.nightly_price_vnd', 'attribute'),
  ('cities.region',              'attribute'),
  ('users.full_name',            'attribute')
) AS t (source_column, role);
