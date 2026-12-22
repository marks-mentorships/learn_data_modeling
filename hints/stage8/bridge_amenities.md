## Hint 1

The first table is done. For the second, the question about a listing is yes or no: does it have at least one of the two?

## Hint 2

Leave the bridge out of the outer `FROM` clause, so no booking can repeat. Test it in `WHERE` with `EXISTS` or `IN`.

## Hint 3

Replace the second statement with this:

```sql
CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
WHERE f.state = 'checked_out'
  AND h.listing_id IN (
    SELECT x.listing_id
    FROM app.listing_amenities x
    JOIN app.amenities a ON a.id = x.amenity_id
    WHERE a.amenity_name IN ('kitchen', 'pool')
  );
```
