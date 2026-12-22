CREATE OR REPLACE TABLE fct_listing_month AS
WITH months AS (SELECT full_date AS month_start FROM dim_date WHERE year = 2020 AND month <= 6 AND day(full_date) = 1),
n AS (SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS c FROM booking_nights GROUP BY ALL),
r AS (SELECT date_trunc('month', r.created_at)::DATE AS month_start, listing_id, count(*) AS c FROM app.reviews r JOIN app.bookings b ON b.id = r.booking_id GROUP BY ALL)
SELECT m.month_start, l.listing_id, coalesce(n.c, 0) AS nights_booked, coalesce(r.c, 0) AS reviews_to_date
FROM months m CROSS JOIN dim_listing l LEFT JOIN n USING (month_start, listing_id) LEFT JOIN r USING (month_start, listing_id);
