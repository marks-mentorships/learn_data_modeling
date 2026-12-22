## Hint 1

First make the 144 rows with nothing in them: every month with every listing. Then attach the numbers.

## Hint 2

`CROSS JOIN` six month rows with `dim_listing`. `LEFT JOIN` your nights per month, and turn NULL into 0. For reviews, count everything written before the next month starts, not only this month's.

## Hint 3

Six month rows from `dim_date`, your nights in a CTE, and one subquery for the reviews:

```sql
WITH months AS (
  SELECT full_date AS month_start FROM dim_date
  WHERE year = 2020 AND month <= 6 AND day(full_date) = 1
), nights AS (
  SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS nights_booked
  FROM booking_nights GROUP BY ALL
)
SELECT m.month_start, l.listing_id,
       coalesce(n.nights_booked, 0) AS nights_booked,
       (SELECT count(*) FROM app.reviews r JOIN app.bookings b ON b.id = r.booking_id
        WHERE b.listing_id = l.listing_id
          AND r.created_at < m.month_start + INTERVAL 1 MONTH) AS reviews_to_date
FROM months m
CROSS JOIN dim_listing l
LEFT JOIN nights n ON n.month_start = m.month_start AND n.listing_id = l.listing_id
```

Put `CREATE OR REPLACE TABLE fct_listing_month AS` in front of it.
