## Hint 1

You have three facts. Summarize each one to one row per region before you join anything.

## Hint 2

Write three CTEs. Each joins `dim_listing_history` and groups by region. `s` has stays and revenue from `fct_bookings` (only `checked_out`). `r` has `count(*)` and `avg(rating)` from `fct_reviews`. `t` has the ticket count from `fct_tickets`. Then join them `USING (region)`.

## Hint 3

The first CTE is below. Write `r` and `t` the same way, without the `WHERE`.

```sql
CREATE OR REPLACE TABLE region_report AS
WITH s AS (
  SELECT l.region, count(*) AS stays, sum(f.amount_vnd) AS revenue_vnd
  FROM fct_bookings f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  WHERE f.state = 'checked_out'
  GROUP BY l.region
), r AS (
  -- reviews and avg_rating per region
), t AS (
  -- tickets per region
)
SELECT region,
       s.stays,
       s.revenue_vnd,
       coalesce(r.reviews, 0) AS reviews,
       r.avg_rating,
       coalesce(r.reviews, 0) / nullif(s.stays, 0) AS review_rate,
       coalesce(t.tickets, 0) AS tickets
FROM s
LEFT JOIN r USING (region)
LEFT JOIN t USING (region);
```
