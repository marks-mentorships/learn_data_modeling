CREATE OR REPLACE TABLE platform_money AS
WITH paid AS (SELECT booking_id, sum(amount_vnd) AS received_vnd FROM app.payments GROUP BY booking_id)
SELECT f.platform, sum(f.amount_vnd) AS booked_vnd, sum(paid.received_vnd) AS received_vnd
FROM fct_bookings f JOIN paid USING (booking_id) WHERE f.state <> 'cancelled' GROUP BY f.platform;
