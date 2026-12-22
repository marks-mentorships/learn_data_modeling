## Hint 1

First make the 144 rows with nothing in them: every month with every listing. Then attach the numbers.

## Hint 2

`CROSS JOIN` six month rows with `dim_listing`. `LEFT JOIN` your nights per month. For reviews, count everything written before the next month starts, not only this month's.

## Hint 3

Months: `SELECT full_date AS month_start FROM dim_date WHERE year = 2020 AND month <= 6 AND day(full_date) = 1`. Reviews: `(SELECT count(*) FROM app.reviews r JOIN app.bookings b ON b.id = r.booking_id WHERE b.listing_id = l.listing_id AND r.created_at < m.month_start + INTERVAL 1 MONTH)`.
