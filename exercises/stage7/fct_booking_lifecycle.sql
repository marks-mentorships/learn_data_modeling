-- Exercise: build an accumulating snapshot
--
-- Goal: one row per booking, with the day of each step.
--
-- app.booking_events has one row per event: booked, confirmed, checked_in,
-- checked_out or cancelled. Some events were saved twice; the first one counts.
--
-- Task:
--   Create the table fct_booking_lifecycle with one row per booking and the columns
--     booking_id
--     booked_on, confirmed_on, checked_in_on, checked_out_on, cancelled_on
--                       DATE, or NULL when the step has not happened
--     days_to_confirm   whole days from booked_on to confirmed_on, or NULL
--
-- Tip: date_diff('day', a, b) counts the days from a to b.
--
-- Check it: press v. Expect 400 rows.

-- one row per booking
CREATE OR REPLACE TABLE fct_booking_lifecycle AS
SELECT b.booking_id,
       b.happened_at::DATE AS booked_on,
       c.happened_at::DATE AS confirmed_on
FROM app.booking_events b
JOIN app.booking_events c ON c.booking_id = b.booking_id AND c.event = 'confirmed'
WHERE b.event = 'booked';
-- TODO: unconfirmed bookings are gone, some appear twice, and columns are missing
