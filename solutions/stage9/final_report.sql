-- one row per region
CREATE OR REPLACE TABLE region_report AS
WITH s AS (
  SELECT l.region, count(*) AS stays, sum(f.amount_vnd) AS revenue_vnd
  FROM fct_bookings f JOIN dim_listing_history l ON l.listing_key = f.listing_key
  WHERE f.state = 'checked_out'
  GROUP BY l.region
), r AS (
  SELECT l.region, count(*) AS reviews, avg(f.rating) AS avg_rating
  FROM fct_reviews f JOIN dim_listing_history l ON l.listing_key = f.listing_key
  GROUP BY l.region
), t AS (
  SELECT l.region, count(*) AS tickets
  FROM fct_tickets f JOIN dim_listing_history l ON l.listing_key = f.listing_key
  GROUP BY l.region
)
SELECT region,
       s.stays,
       s.revenue_vnd,
       coalesce(r.reviews, 0) AS reviews,
       r.avg_rating,
       coalesce(r.reviews, 0) / nullif(s.stays, 0) AS review_rate,
       coalesce(t.tickets, 0) AS tickets
FROM s
LEFT JOIN r USING (region)
LEFT JOIN t USING (region);
