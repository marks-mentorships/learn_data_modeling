## Hint 1

The LEFT JOIN keeps all bookings, but gives NULL where there is no guest. Which function replaces NULL with another value?

## Hint 2

`coalesce(g.guest_key, -1) AS guest_key` handles both the empty `user_id` and the deleted accounts. The date keys come from `strftime`.

## Hint 3

Add `coalesce(g.guest_key, -1) AS guest_key`, `strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key` and `strftime(b.check_in, '%Y%m%d')::INTEGER AS check_in_date_key`.
