CREATE OR REPLACE TABLE platform_money AS
SELECT f.platform, sum(DISTINCT f.amount_vnd) AS booked_vnd, sum(p.amount_vnd) AS received_vnd
FROM fct_bookings f LEFT JOIN app.payments p ON p.booking_id = f.booking_id
WHERE f.state <> 'cancelled' GROUP BY f.platform;
