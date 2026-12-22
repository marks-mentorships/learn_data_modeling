## Hint 1

Three facts, so three CTEs. Each one joins `dim_listing_history` and groups by region. Then join three small results.

## Hint 2

`s` for stays and revenue from `fct_bookings` (only `checked_out`), `r` for `count(*)` and `avg(rating)` from `fct_reviews`, `t` for tickets. Join them `USING (region)`.

## Hint 3

Final select: `SELECT region, s.stays, s.revenue_vnd, r.reviews, r.avg_rating, r.reviews / s.stays AS review_rate, t.tickets FROM s LEFT JOIN r USING (region) LEFT JOIN t USING (region)`.
