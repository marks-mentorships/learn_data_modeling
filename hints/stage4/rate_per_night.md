## Hint 1

Total money divided by total nights is one division, done once per group.

## Hint 2

`sum(f.amount_vnd) / sum(f.nights)`. For guests use `count(DISTINCT ...)`, and leave `-1` out of that count only, not out of the whole query.

## Hint 3

`count(DISTINCT f.guest_key) FILTER (WHERE f.guest_key <> -1) AS guests` leaves the unknown guest out of the count and keeps their money in the rate.
