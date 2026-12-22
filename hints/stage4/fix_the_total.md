## Hint 1

What is the grain of `app.payments`? The join would be safe if it had one row per booking.

## Hint 2

Sum the payments per booking in a CTE first. Then `LEFT JOIN` the CTE, so that bookings with no payment stay.

## Hint 3

Build the payments CTE. It goes right after `CREATE OR REPLACE TABLE platform_money AS`:

```sql
WITH paid AS (
  SELECT booking_id, sum(amount_vnd) AS received_vnd
  FROM app.payments
  GROUP BY booking_id
)
```

Then change the main query in these places:

```sql
sum(paid.received_vnd) AS received_vnd
...
FROM fct_bookings f
LEFT JOIN paid ON paid.booking_id = f.booking_id
```
