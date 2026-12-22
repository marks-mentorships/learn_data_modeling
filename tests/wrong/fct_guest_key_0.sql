CREATE OR REPLACE TABLE fct_bookings AS
SELECT id AS booking_id, coalesce(user_id, -1) AS guest_key, listing_id, strftime(created_at, '%Y%m%d')::INTEGER AS booked_date_key,
  strftime(check_in, '%Y%m%d')::INTEGER AS check_in_date_key, platform, state, nights, adults + children + babies AS guests, amount_vnd FROM app.bookings;
