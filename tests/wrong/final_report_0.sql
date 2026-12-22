CREATE OR REPLACE TABLE region_report AS
SELECT l.region, count(DISTINCT f.booking_id) AS stays, sum(f.amount_vnd) AS revenue_vnd, count(DISTINCT r.review_id) AS reviews, avg(r.rating) AS avg_rating,
  count(DISTINCT r.review_id) / count(DISTINCT f.booking_id) AS review_rate, count(DISTINCT t.ticket_id) AS tickets
FROM fct_bookings f JOIN dim_listing_history l USING (listing_key) LEFT JOIN fct_reviews r USING (booking_id) LEFT JOIN fct_tickets t ON t.listing_key = f.listing_key
WHERE f.state = 'checked_out' GROUP BY ALL;
