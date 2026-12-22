-- Exercise: build dim_guest
--
-- Goal: one row for every person with an account, also if they never booked.
--
-- Task:
--   Create the table dim_guest with one row per user and the columns
--     guest_id        app.users.id
--     full_name
--     email
--     country_name    from app.countries
--     signed_up_on    the DATE part of signed_up_at
--
-- Tip: value::DATE turns a timestamp into a date and drops the time of day.
--
-- Check it: press v. Expect 80 rows.

-- one row per guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT DISTINCT u.id AS guest_id,
       u.full_name,
       u.email,
       u.country_code,
       u.signed_up_at
FROM app.users u
JOIN app.bookings b ON b.user_id = u.id;
-- TODO: this keeps only guests who booked, and two columns are not right yet
