CREATE OR REPLACE TABLE listings_per_city AS
SELECT l.city_name, count(*) AS listings, count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM fct_bookings f WHERE f.listing_key = l.listing_key)) AS never_booked
FROM dim_listing_history l WHERE l.is_current GROUP BY ALL;
