CREATE OR REPLACE TABLE listings_per_city AS
SELECT city_name, count(*) AS listings, 0 AS never_booked FROM dim_listing_history GROUP BY ALL;
