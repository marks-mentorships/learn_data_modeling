CREATE OR REPLACE TABLE room_type_revenue AS
SELECT booked.room_type  AS room_type_when_booked,
       now.room_type     AS room_type_now,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history AS booked ON booked.listing_key = f.listing_key
JOIN dim_listing_history AS now    ON now.listing_id = booked.listing_id AND now.is_current
WHERE f.state = 'checked_out'
GROUP BY booked.room_type, now.room_type;
