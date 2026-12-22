## Hint 1

The scaffold is right for a listing with no tickets. What happens to the other numbers when a listing has three tickets? What does `tickets` count when a listing has one?

## Hint 2

Count each fact on its own first: one CTE for bookings and one for tickets, each with one row per listing. Then join both to `dim_listing`.

## Hint 3

```sql
WITH b AS (
  SELECT listing_id, count(*) AS bookings, sum(amount_vnd) AS booked_vnd
  FROM fct_bookings
  GROUP BY listing_id
), t AS (
  SELECT listing_id, count(*) AS tickets
  FROM app.tickets
  GROUP BY listing_id
)
```

The `WITH` block goes right after `CREATE OR REPLACE TABLE listing_activity AS`. In the main query, `LEFT JOIN` both `b` and `t` to `dim_listing` on `listing_id`. Wrap each of the three numbers in `coalesce(..., 0)`.
