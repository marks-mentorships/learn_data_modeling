## Hint 1

The measures live in `fct_bookings` and the words to group by live in `dim_listing`. One join connects them.

## Hint 2

`FROM fct_bookings f JOIN dim_listing l USING (listing_id)`, a `WHERE` on the state, then `GROUP BY` the two attributes.

## Hint 3

Nearly the whole query. Add the three measures where the comment is:

```sql
CREATE OR REPLACE TABLE region_revenue AS
SELECT l.region,
       l.room_type,
       -- count(*), sum of nights, sum of amount_vnd, with the column names from the task
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.region, l.room_type;
```

The measures are `count(*) AS bookings`, `sum(f.nights) AS nights` and `sum(f.amount_vnd) AS revenue_vnd`.
