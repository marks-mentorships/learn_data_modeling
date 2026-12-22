CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h   ON h.listing_key = f.listing_key
JOIN app.listing_amenities x ON x.listing_id = h.listing_id
JOIN app.amenities a         ON a.id = x.amenity_id
WHERE f.state = 'checked_out'
GROUP BY a.amenity_name;

CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
WHERE f.state = 'checked_out'
  AND EXISTS (
    SELECT 1
    FROM app.listing_amenities x
    JOIN app.amenities a ON a.id = x.amenity_id
    WHERE x.listing_id = h.listing_id
      AND a.amenity_name IN ('kitchen', 'pool')
  );
