CREATE OR REPLACE TABLE city_support AS
WITH b AS (
  SELECT l.city_name, d.month, count(*) AS bookings
  FROM fct_bookings f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  JOIN dim_date d            ON d.date_key = f.booked_date_key
  WHERE d.year = 2020
  GROUP BY ALL
), t AS (
  SELECT l.city_name, d.month, count(*) AS tickets
  FROM fct_tickets f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  JOIN dim_date d            ON d.date_key = f.opened_date_key
  WHERE d.year = 2020
  GROUP BY ALL
)
SELECT city_name,
       month,
       coalesce(b.bookings, 0) AS bookings,
       coalesce(t.tickets, 0)  AS tickets,
       coalesce(t.tickets, 0) / nullif(b.bookings, 0) AS tickets_per_booking
FROM b
FULL JOIN t USING (city_name, month);
