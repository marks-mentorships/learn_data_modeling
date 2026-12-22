CREATE OR REPLACE TABLE dim_guest AS
SELECT row_number() OVER (ORDER BY u.email) AS guest_key, u.id AS guest_id, u.full_name, c.country_name
FROM app.users u LEFT JOIN app.countries c USING (country_code);
