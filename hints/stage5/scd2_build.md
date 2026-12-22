## Hint 1

The end of a version is the start of the next version of the same listing. Which window function looks at the next row?

## Hint 2

`lead(changed_on, 1, DATE '9999-12-31') OVER (PARTITION BY listing_id ORDER BY changed_on)` is `valid_to`. The key is a `row_number()` ordered by listing and then by start day.

## Hint 3

Compute `valid_to` in a CTE called `versions`. Then number the rows, add the flag, and join the names.

```sql
CREATE OR REPLACE TABLE dim_listing_history AS
WITH versions AS (
  SELECT listing_id, room_type, nightly_price_vnd,
         changed_on AS valid_from,
         lead(changed_on, 1, DATE '9999-12-31')
           OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
  FROM app.listing_changes
)
SELECT row_number() OVER (ORDER BY v.listing_id, v.valid_from) AS listing_key,
       v.listing_id, l.title, c.city_name, c.region,
       v.room_type, v.nightly_price_vnd, v.valid_from, v.valid_to,
       v.valid_to = DATE '9999-12-31' AS is_current
FROM versions v
JOIN app.listings l ON ...   -- the listing of this version
JOIN app.cities c   ON ...;  -- the city of that listing
```
