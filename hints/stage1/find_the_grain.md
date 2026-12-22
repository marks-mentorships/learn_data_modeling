## Hint 1

Read a few rows of each table and finish the sentence "one row per ...". The words after "per" are your columns.

## Hint 2

Two of the tables connect two things, so each needs two columns. One table records changes over time, so it needs the thing and the date. A booking gets at most one review.

## Hint 3

```sql
CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES
  ('countries',         'country_code'),
  ('listing_hosts',     'listing_id, host_id'),
  ('listing_amenities', 'listing_id, amenity_id'),
  ('listing_changes',   'listing_id, changed_on'),
  ('reviews',           'booking_id')
) AS t (table_name, key_columns);
```
