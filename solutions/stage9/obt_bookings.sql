-- one row per booking
CREATE OR REPLACE TABLE obt_bookings AS
SELECT f.booking_id,
       booked.full_date   AS booked_on,
       booked.month_name  AS booked_month_name,
       check_in.full_date AS check_in_on,
       g.country_name     AS guest_country,
       l.city_name,
       l.region,
       l.room_type,
       f.platform,
       f.state,
       f.nights,
       f.amount_vnd
FROM fct_bookings f
JOIN dim_date AS booked      ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in    ON check_in.date_key = f.check_in_date_key
JOIN dim_guest g             ON g.guest_key = f.guest_key
JOIN dim_listing_history l   ON l.listing_key = f.listing_key;
