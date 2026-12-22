CREATE OR REPLACE TABLE region_revenue AS
SELECT l.region,
       l.room_type,
       count(*)          AS bookings,
       sum(f.nights)     AS nights,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.region, l.room_type;
