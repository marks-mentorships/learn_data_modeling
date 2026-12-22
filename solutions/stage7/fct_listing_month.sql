-- one row per listing and month
CREATE OR REPLACE TABLE fct_listing_month AS
WITH months AS (
  SELECT full_date AS month_start, (full_date + INTERVAL 1 MONTH)::DATE AS next_month
  FROM dim_date
  WHERE year = 2020 AND month <= 6 AND day(full_date) = 1
), nights AS (
  SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS nights_booked
  FROM booking_nights
  GROUP BY ALL
), reviews AS (
  SELECT b.listing_id, r.created_at
  FROM app.reviews r
  JOIN app.bookings b ON b.id = r.booking_id
)
SELECT m.month_start,
       l.listing_id,
       coalesce(n.nights_booked, 0) AS nights_booked,
       (SELECT count(*) FROM reviews r
        WHERE r.listing_id = l.listing_id AND r.created_at < m.next_month) AS reviews_to_date
FROM months m
CROSS JOIN dim_listing l
LEFT JOIN nights n ON n.month_start = m.month_start AND n.listing_id = l.listing_id;
