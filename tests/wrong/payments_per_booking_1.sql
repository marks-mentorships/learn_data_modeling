CREATE OR REPLACE TABLE booking_payments AS
SELECT b.id AS booking_id, count(p.id) AS payments, sum(p.amount_vnd) AS received_vnd
FROM app.bookings b LEFT JOIN app.payments p ON p.booking_id = b.id GROUP BY b.id;
