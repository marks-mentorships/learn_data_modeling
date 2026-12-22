-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
       strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
       b.platform,
       b.state,
       b.nights,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id
JOIN dim_listing_history h
  ON  h.listing_id = b.listing_id
  AND b.created_at::DATE >= h.valid_from
  AND b.created_at::DATE <  h.valid_to;
