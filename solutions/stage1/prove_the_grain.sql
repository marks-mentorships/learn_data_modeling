CREATE OR REPLACE TABLE grain_checks AS
SELECT 'users' AS table_name,
       count(*) AS total_rows,
       count(DISTINCT full_name) AS distinct_keys,
       count(*) = count(DISTINCT full_name) AS claim_holds
FROM app.users
UNION ALL
SELECT 'reviews', count(*), count(DISTINCT booking_id),
       count(*) = count(DISTINCT booking_id)
FROM app.reviews
UNION ALL
SELECT 'booking_events', count(*), count(DISTINCT (booking_id, event)),
       count(*) = count(DISTINCT (booking_id, event))
FROM app.booking_events;
