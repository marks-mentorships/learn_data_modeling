-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT id               AS booking_id,
       user_id          AS guest_id,
       listing_id,
       created_at::DATE AS booked_on,
       check_in         AS check_in_on,
       platform,
       state,
       nights,
       adults + children + babies AS guests,
       amount_vnd
FROM app.bookings;
