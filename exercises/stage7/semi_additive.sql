-- Exercise: sum over listings, not over months
--
-- Goal: one line per quarter, from the monthly snapshot.
--
-- fct_listing_month and dim_date exist already.
--
-- Task:
--   Create the table quarter_report with one row per quarter of 2020 (1 and 2)
--   and the columns
--     quarter
--     nights_booked     all nights booked in the quarter
--     reviews_to_date   reviews of all listings at the end of the quarter
--
-- Check it: press v. The last quarter must show 181 reviews: that is all
-- the reviews in app.reviews.

CREATE OR REPLACE TABLE quarter_report AS
SELECT quarter(month_start) AS quarter,
       sum(nights_booked)   AS nights_booked,
       sum(reviews_to_date) AS reviews_to_date
FROM fct_listing_month
GROUP BY quarter(month_start);
-- TODO: January's reviews are counted again in February and in March
