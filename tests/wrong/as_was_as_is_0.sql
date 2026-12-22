CREATE OR REPLACE TABLE room_type_revenue AS
SELECT booked.room_type AS room_type_when_booked, n.room_type AS room_type_now, sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f JOIN dim_listing_history booked USING (listing_key) JOIN dim_listing_history n ON n.listing_id = booked.listing_id
WHERE f.state = 'checked_out' GROUP BY ALL;
