## Hint 1

Which of your tables has a row for a listing that nobody booked?

## Hint 2

Start from the current rows of `dim_listing_history`: one per listing. A listing counts as booked if **any** of its versions appears in the fact. So compare on `listing_id`, not on `listing_key`.

## Hint 3

List the booked listings in a CTE, `LEFT JOIN` it to the current listings, and count the rows without a match. `FILTER` counts only the rows that pass its condition.

```sql
CREATE OR REPLACE TABLE listings_per_city AS
WITH booked AS (
  SELECT DISTINCT h.listing_id
  FROM fct_bookings f
  JOIN dim_listing_history h ON h.listing_key = f.listing_key
)
SELECT l.city_name,
       count(*) AS listings,
       count(*) FILTER (WHERE booked.listing_id IS NULL) AS never_booked
FROM dim_listing_history l
LEFT JOIN booked ON booked.listing_id = l.listing_id
WHERE l.is_current
GROUP BY l.city_name;
```
