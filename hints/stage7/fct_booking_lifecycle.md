## Hint 1

A self-join per step drops rows or repeats them. One pass with `GROUP BY booking_id` can fill all five columns.

## Hint 2

An aggregate can look at some rows only: `min(happened_at) FILTER (WHERE event = 'confirmed')`. `min` also solves the double events.

## Hint 3

Write that line for each of the five events with `::DATE` after the filter, group by `booking_id` in a CTE, and add `date_diff('day', booked_on, confirmed_on) AS days_to_confirm` outside it.
