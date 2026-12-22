CREATE OR REPLACE TABLE dim_guest AS
SELECT DISTINCT u.id AS guest_id, u.full_name, u.email, c.country_name, u.signed_up_at::DATE AS signed_up_on
FROM app.users u JOIN app.countries c USING (country_code) JOIN app.bookings b ON b.user_id = u.id;
