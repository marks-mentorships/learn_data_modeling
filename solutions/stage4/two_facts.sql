-- one row per listing
CREATE OR REPLACE TABLE listing_activity AS
WITH b AS (
  SELECT listing_id, count(*) AS bookings, sum(amount_vnd) AS booked_vnd
  FROM fct_bookings
  GROUP BY listing_id
), t AS (
  SELECT listing_id, count(*) AS tickets
  FROM app.tickets
  GROUP BY listing_id
)
SELECT l.listing_id,
       l.title,
       coalesce(b.bookings, 0)   AS bookings,
       coalesce(b.booked_vnd, 0) AS booked_vnd,
       coalesce(t.tickets, 0)    AS tickets
FROM dim_listing l
LEFT JOIN b ON b.listing_id = l.listing_id
LEFT JOIN t ON t.listing_id = l.listing_id;
