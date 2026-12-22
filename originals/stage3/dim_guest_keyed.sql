-- Exercise: add a surrogate key and an unknown guest
--
-- Goal: rebuild dim_guest with its own key and a row for "we do not know".
--
-- Task:
--   Create the table dim_guest with the columns
--     guest_key      1, 2, 3, ... in the order of email
--     guest_id       the app's id
--     full_name
--     country_name
--   and one extra row for unknown guests:
--     -1, NULL, 'Unknown', 'Unknown'
--
-- Check it: press v. Expect 81 rows.

-- one row per guest, plus the unknown guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT u.id AS guest_key,
       u.id AS guest_id,
       u.full_name,
       c.country_name
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code;
-- TODO: make a real surrogate key with row_number(), and add the unknown row
