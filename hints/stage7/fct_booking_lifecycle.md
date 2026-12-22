## Hint 1

A self-join per step drops rows or repeats them. One pass with `GROUP BY booking_id` can fill all five date columns.

## Hint 2

An aggregate can look at some rows only: `min(happened_at) FILTER (WHERE event = 'confirmed')`. `min` also solves the double events. Cast the result with `::DATE`.

## Hint 3

One such line per event in a CTE, then the lag outside it:

```sql
WITH steps AS (
  SELECT booking_id,
         min(happened_at) FILTER (WHERE event = 'booked')::DATE      AS booked_on,
         min(happened_at) FILTER (WHERE event = 'confirmed')::DATE   AS confirmed_on,
         min(happened_at) FILTER (WHERE event = 'checked_in')::DATE  AS checked_in_on,
         -- add checked_out_on and cancelled_on the same way
  FROM app.booking_events
  GROUP BY booking_id
)
SELECT *, date_diff('day', booked_on, confirmed_on) AS days_to_confirm
FROM steps
```

Put `CREATE OR REPLACE TABLE fct_booking_lifecycle AS` in front of it.
