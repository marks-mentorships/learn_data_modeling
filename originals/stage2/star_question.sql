-- Exercise: ask the star a question
--
-- Goal: which region and room type earn the most?
--
-- Your tables fct_bookings, dim_listing and dim_guest exist already.
--
-- Task:
--   Create the table region_revenue from the star (not from app tables), for
--   bookings with state 'checked_out', with the columns
--     region
--     room_type
--     bookings      number of bookings
--     nights        total nights
--     revenue_vnd   total amount_vnd
--
-- Check it: press v. Compare the length of this query with app_question.

CREATE OR REPLACE TABLE region_revenue AS
SELECT region,
       room_type
FROM dim_listing;
-- TODO: start from the fact, join the dimension, filter, and add the measures
