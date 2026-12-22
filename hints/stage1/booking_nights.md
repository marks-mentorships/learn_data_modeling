## Hint 1

You need a number for each night: 0, 1, 2 and so on, up to `nights - 1`. `range(nights)` makes that list and `unnest` turns the list into rows.

## Hint 2

Do it in two steps. First a CTE with `unnest(range(nights)) AS n`. Then select `check_in + n::INTEGER` as the night and divide the amount by `nights`.

## Hint 3

```sql
CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (
  SELECT id, listing_id, check_in, nights, amount_vnd,
         unnest(range(nights)) AS n
  FROM app.bookings
  WHERE state <> 'cancelled'
)
SELECT id                    AS booking_id,
       listing_id,
       check_in + n::INTEGER AS night,
       amount_vnd / nights   AS amount_vnd
FROM numbered;
```
