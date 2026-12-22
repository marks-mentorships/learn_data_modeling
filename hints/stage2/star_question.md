## Hint 1

The measures live in `fct_bookings` and the words to group by live in `dim_listing`. One join connects them.

## Hint 2

`FROM fct_bookings f JOIN dim_listing l USING (listing_id)`, a `WHERE` on the state, then `GROUP BY` the two attributes.

## Hint 3

Select `l.region, l.room_type, count(*) AS bookings, sum(f.nights) AS nights, sum(f.amount_vnd) AS revenue_vnd`, with `WHERE f.state = 'checked_out'` and `GROUP BY l.region, l.room_type`.
