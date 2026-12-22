-- one row per review
CREATE OR REPLACE TABLE fct_reviews AS
SELECT r.id AS review_id,
       r.booking_id,
       f.guest_key,
       f.listing_key,
       strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key,
       r.rating
FROM app.reviews r
JOIN fct_bookings f ON f.booking_id = r.booking_id;
