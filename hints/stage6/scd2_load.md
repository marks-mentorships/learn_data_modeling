## Hint 1

Do the closing first. After it, "listings with no current row" is exactly the list you must insert: the three you closed, and the new one.

## Hint 2

The update joins `incoming` to current rows and tests both columns with `IS DISTINCT FROM`. The insert uses `NOT EXISTS` to find listings with no current row. New keys start above `(SELECT max(listing_key) FROM dim_listing_history)`.

## Hint 3

The first statement closes the changed rows.

```sql
UPDATE dim_listing_history AS h
SET valid_to = DATE '2020-07-01', is_current = false
FROM incoming i
WHERE i.listing_id = h.listing_id
  AND h.is_current
  AND (i.room_type IS DISTINCT FROM h.room_type
       OR i.nightly_price_vnd IS DISTINCT FROM h.nightly_price_vnd);
```

The second one inserts a row where no current row exists. Fill in the list of nine columns after `listing_key`, in the same order in both places.

```sql
INSERT INTO dim_listing_history (listing_key, ...)
SELECT (SELECT max(listing_key) FROM dim_listing_history)
         + row_number() OVER (ORDER BY i.listing_id),
       ...
FROM incoming i
WHERE NOT EXISTS (
  SELECT 1 FROM dim_listing_history h
  WHERE h.listing_id = i.listing_id AND h.is_current
);
```
