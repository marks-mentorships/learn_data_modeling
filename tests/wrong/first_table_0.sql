CREATE OR REPLACE TABLE bookings_by_state AS
SELECT state, count(DISTINCT listing_id) AS bookings FROM app.bookings GROUP BY state;
