-- one row per guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT u.id AS guest_id,
       u.full_name,
       u.email,
       c.country_name,
       u.signed_up_at::DATE AS signed_up_on
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code;
