-- Exercise: sort columns into roles
--
-- Goal: decide what each source column becomes in a star schema.
--
-- Task:
--   Replace each '?' with one of
--     'measure'     a number about the booking that you add up
--     'key'         points at another table
--     'attribute'   describes a guest or a listing
--
-- Check it: press v.

CREATE OR REPLACE TABLE column_roles AS
SELECT * FROM (VALUES
  ('bookings.amount_vnd',        '?'),
  ('bookings.nights',            '?'),
  ('bookings.adults',            '?'),
  ('bookings.user_id',           '?'),
  ('bookings.listing_id',        '?'),
  ('listings.room_type',         '?'),
  ('listings.nightly_price_vnd', '?'),
  ('cities.region',              '?'),
  ('users.full_name',            '?')
) AS t (source_column, role);
