## Hint 1

The `LEFT JOIN` keeps all bookings, but `guest_key` is NULL where there is no guest. Which function replaces NULL with another value? The two date keys are new columns.

## Hint 2

Wrap the key in `coalesce` with `-1` as the fallback. Make each date key with `strftime`, as in the tip: one from `b.created_at`, one from `b.check_in`.

## Hint 3

Replace the `g.guest_key` line with this line, and add the two date keys:

```sql
coalesce(g.guest_key, -1) AS guest_key,
strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
```
