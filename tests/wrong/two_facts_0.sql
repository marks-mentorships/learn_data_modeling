CREATE OR REPLACE TABLE listing_activity AS
SELECT l.listing_id, l.title, count(DISTINCT f.booking_id) AS bookings, coalesce(sum(f.amount_vnd), 0) AS booked_vnd, count(DISTINCT t.id) AS tickets
FROM dim_listing l LEFT JOIN fct_bookings f USING (listing_id) LEFT JOIN app.tickets t ON t.listing_id = l.listing_id GROUP BY ALL;
