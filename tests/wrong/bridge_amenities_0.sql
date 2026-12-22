CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name, sum(f.amount_vnd) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key)
JOIN app.listing_amenities x ON x.listing_id = h.listing_id JOIN app.amenities a ON a.id = x.amenity_id WHERE f.state = 'checked_out' GROUP BY ALL;
CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(f.amount_vnd) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key) WHERE f.state = 'checked_out'
AND h.listing_id IN (SELECT listing_id FROM app.listing_amenities WHERE amenity_id = 2) AND h.listing_id IN (SELECT listing_id FROM app.listing_amenities WHERE amenity_id = 3);
