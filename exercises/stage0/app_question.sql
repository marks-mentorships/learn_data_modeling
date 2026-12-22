-- Exercise: answer a question from the app tables
--
-- Goal: revenue per city, straight from the app's own tables. You will answer
-- the same kind of question again in Stage 2, from a star schema.
--
-- Task:
--   Create the table city_revenue with one row per city and the columns
--     city_name
--     country_name
--     revenue_vnd    total amount_vnd of the bookings with state 'checked_out'
--
--   The path: app.bookings.listing_id -> app.listings.id
--             app.listings.city_id    -> app.cities.id
--             app.cities.country_code -> app.countries.country_code
--
-- Check it: press v. Expect 6 rows that add up to 993,750,000.

CREATE OR REPLACE TABLE city_revenue AS
SELECT l.city_id,
       sum(b.amount_vnd) AS revenue_vnd
FROM app.bookings b
JOIN app.listings l ON l.id = b.listing_id
GROUP BY l.city_id;
-- TODO: join the city and the country, and keep only checked_out bookings
