CREATE OR REPLACE TABLE quarter_report AS
SELECT quarter(month_start) AS quarter, sum(nights_booked) AS nights_booked, max(reviews_to_date) AS reviews_to_date
FROM fct_listing_month GROUP BY ALL;
