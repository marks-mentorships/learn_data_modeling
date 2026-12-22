-- Exercise: build your first table
--
-- Goal: count the bookings in each state.
--
-- Task:
--   Create the table bookings_by_state with one row per state and the columns
--     state      the booking state
--     bookings   how many bookings are in that state
--   Read from app.bookings.
--
-- Try it: python play.py first_table
--         .read exercises/stage0/first_table.sql
--         FROM bookings_by_state;
-- Check it: press v. Expect 5 rows.

CREATE OR REPLACE TABLE bookings_by_state AS
SELECT state
FROM app.bookings;
-- TODO: add the count, and group the rows
