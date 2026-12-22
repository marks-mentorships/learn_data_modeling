CREATE OR REPLACE TABLE obt_bookings AS
SELECT f.booking_id, b.full_date AS booked_on, b.month_name AS booked_month_name, c.full_date AS check_in_on, g.country_name AS guest_country,
  l.city_name, l.region, l.room_type, f.platform, f.state, f.nights, f.amount_vnd
FROM fct_bookings f JOIN dim_date b ON b.date_key = f.booked_date_key JOIN dim_date c ON c.date_key = f.check_in_date_key
JOIN dim_guest g USING (guest_key) JOIN dim_listing_history l ON l.listing_key = f.listing_key AND l.is_current;
