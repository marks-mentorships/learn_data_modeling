CREATE OR REPLACE TABLE room_type_rates AS
SELECT l.room_type,
       sum(f.amount_vnd) / sum(f.nights) AS vnd_per_night,
       count(DISTINCT f.guest_key) FILTER (WHERE f.guest_key <> -1) AS guests
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.room_type;
