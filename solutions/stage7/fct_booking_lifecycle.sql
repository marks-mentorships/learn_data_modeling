-- one row per booking
CREATE OR REPLACE TABLE fct_booking_lifecycle AS
WITH steps AS (
  SELECT booking_id,
         min(happened_at) FILTER (WHERE event = 'booked')::DATE      AS booked_on,
         min(happened_at) FILTER (WHERE event = 'confirmed')::DATE   AS confirmed_on,
         min(happened_at) FILTER (WHERE event = 'checked_in')::DATE  AS checked_in_on,
         min(happened_at) FILTER (WHERE event = 'checked_out')::DATE AS checked_out_on,
         min(happened_at) FILTER (WHERE event = 'cancelled')::DATE   AS cancelled_on
  FROM app.booking_events
  GROUP BY booking_id
)
SELECT *, date_diff('day', booked_on, confirmed_on) AS days_to_confirm
FROM steps;
