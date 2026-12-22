-- one row per guest, plus the unknown guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT row_number() OVER (ORDER BY u.email) AS guest_key,
       u.id AS guest_id,
       u.full_name,
       c.country_name
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code
UNION ALL
SELECT -1, NULL, 'Unknown', 'Unknown';
