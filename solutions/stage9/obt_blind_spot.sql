CREATE OR REPLACE TABLE listings_per_city AS
WITH booked AS (
  SELECT DISTINCT h.listing_id
  FROM fct_bookings f
  JOIN dim_listing_history h ON h.listing_key = f.listing_key
)
SELECT l.city_name,
       count(*) AS listings,
       count(*) FILTER (WHERE booked.listing_id IS NULL) AS never_booked
FROM dim_listing_history l
LEFT JOIN booked ON booked.listing_id = l.listing_id
WHERE l.is_current
GROUP BY l.city_name;
