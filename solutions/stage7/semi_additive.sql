CREATE OR REPLACE TABLE quarter_report AS
SELECT quarter(month_start) AS quarter,
       sum(nights_booked)   AS nights_booked,
       sum(reviews_to_date) FILTER (WHERE month(month_start) IN (3, 6)) AS reviews_to_date
FROM fct_listing_month
GROUP BY quarter(month_start);
