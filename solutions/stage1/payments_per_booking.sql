-- one row per booking
CREATE OR REPLACE TABLE booking_payments AS
SELECT b.id                           AS booking_id,
       count(p.id)                    AS payments,
       coalesce(sum(p.amount_vnd), 0) AS received_vnd
FROM app.bookings b
LEFT JOIN app.payments p ON p.booking_id = b.id
GROUP BY b.id;
