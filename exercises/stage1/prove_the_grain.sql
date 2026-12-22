-- Exercise: test three claims about grain
--
-- A teammate says:
--   users           has one row per full_name
--   reviews         has one row per booking_id
--   booking_events  has one row per booking_id and event
--
-- Task:
--   Create the table grain_checks with one row per claim and the columns
--     table_name     'users', 'reviews' or 'booking_events'
--     total_rows     count(*)
--     distinct_keys  how many different values the claimed key has
--     claim_holds    true when the two counts are equal
--   The first claim is done. Add the other two with UNION ALL.
--
-- Tip: count(DISTINCT (a, b)) counts different pairs. Mind the inner brackets.
--
-- Check it: press v. Expect 3 rows. One claim holds.

CREATE OR REPLACE TABLE grain_checks AS
SELECT 'users' AS table_name,
       count(*) AS total_rows,
       count(DISTINCT full_name) AS distinct_keys,
       count(*) = count(DISTINCT full_name) AS claim_holds
FROM app.users;
-- TODO: replace the ; above, and add reviews and booking_events
