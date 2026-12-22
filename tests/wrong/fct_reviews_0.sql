CREATE OR REPLACE TABLE fct_reviews AS
SELECT r.id AS review_id, r.booking_id, f.guest_key, h.listing_key, strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key, r.rating
FROM app.reviews r JOIN fct_bookings f ON f.booking_id = r.booking_id JOIN app.bookings b ON b.id = r.booking_id
JOIN dim_listing_history h ON h.listing_id = b.listing_id AND r.created_at::DATE >= h.valid_from AND r.created_at::DATE < h.valid_to;
