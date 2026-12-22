CREATE OR REPLACE TABLE city_support AS
WITH b AS (SELECT city_name, month, count(*) AS bookings FROM fct_bookings f JOIN dim_listing_history USING (listing_key) JOIN dim_date d ON d.date_key = f.booked_date_key WHERE year = 2020 GROUP BY ALL),
t AS (SELECT city_name, month, count(*) AS tickets FROM fct_tickets f JOIN dim_listing_history USING (listing_key) JOIN dim_date d ON d.date_key = f.opened_date_key WHERE year = 2020 GROUP BY ALL)
SELECT city_name, month, bookings, coalesce(tickets, 0) AS tickets, coalesce(tickets, 0) / bookings AS tickets_per_booking FROM b LEFT JOIN t USING (city_name, month);
