## Hint 1

The scaffold is right for a listing with no tickets or one ticket. What happens with three?

## Hint 2

Count each fact on its own first: one CTE for bookings and one for tickets, each with one row per listing. Then join both to `dim_listing`.

## Hint 3

`WITH b AS (SELECT listing_id, count(*) AS bookings, sum(amount_vnd) AS booked_vnd FROM fct_bookings GROUP BY listing_id), t AS (SELECT listing_id, count(*) AS tickets FROM app.tickets GROUP BY listing_id)`, then LEFT JOIN both and wrap each number in `coalesce(..., 0)`.
