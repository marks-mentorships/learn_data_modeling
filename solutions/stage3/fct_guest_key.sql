-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       coalesce(g.guest_key, -1) AS guest_key,
       b.listing_id,
       strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
       strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
       b.platform,
       b.state,
       b.nights,
       b.adults + b.children + b.babies AS guests,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id;
