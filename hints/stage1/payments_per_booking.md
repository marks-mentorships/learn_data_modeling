## Hint 1

The table that defines the grain goes first in `FROM`. You want every booking, so start from `app.bookings`.

## Hint 2

`LEFT JOIN app.payments` keeps bookings with no match, with NULL in the payment columns. `count(p.id)` skips those NULLs. `count(*)` does not.

## Hint 3

```sql
CREATE OR REPLACE TABLE booking_payments AS
SELECT b.id                           AS booking_id,
       count(p.id)                    AS payments,
       coalesce(sum(p.amount_vnd), 0) AS received_vnd
FROM app.bookings b
LEFT JOIN app.payments p ON p.booking_id = b.id
GROUP BY b.id;
```
