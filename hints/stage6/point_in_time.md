## Hint 1

Matching on `listing_id` finds all versions. You need one more fact to pick one: the day of the booking.

## Hint 2

Add two conditions to the join: the booking day is on or after `valid_from`, and before `valid_to`. Do not use `BETWEEN`.

## Hint 3

Keep the rest of the query. Replace the last join with this one.

```sql
JOIN dim_listing_history h
  ON  h.listing_id = b.listing_id
  AND b.created_at::DATE >= h.valid_from
  AND b.created_at::DATE <  h.valid_to
```
