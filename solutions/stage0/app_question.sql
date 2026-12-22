CREATE OR REPLACE TABLE city_revenue AS
SELECT c.city_name,
       co.country_name,
       sum(b.amount_vnd) AS revenue_vnd
FROM app.bookings b
JOIN app.listings l   ON l.id = b.listing_id
JOIN app.cities c     ON c.id = l.city_id
JOIN app.countries co ON co.country_code = c.country_code
WHERE b.state = 'checked_out'
GROUP BY c.city_name, co.country_name;
