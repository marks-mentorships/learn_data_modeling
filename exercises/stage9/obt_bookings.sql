-- Exercise: build one big table
--
-- Goal: a table the marketing team can use without writing a join.
--
-- fct_bookings, dim_guest, dim_listing_history and dim_date exist already.
--
-- Task:
--   Create the table obt_bookings with one row per booking, all 400, and the columns
--     booking_id
--     booked_on           DATE, from dim_date
--     booked_month_name   such as 'January'
--     check_in_on         DATE, from dim_date
--     guest_country       'Unknown' for unknown guests
--     city_name, region, room_type     as they were when the guest booked
--     platform, state, nights, amount_vnd
--
-- Check it: press v. The amounts add up to 1,306,100,000.

-- one row per booking
CREATE OR REPLACE TABLE obt_bookings AS
SELECT f.booking_id,
       f.platform,
       f.state,
       f.nights,
       f.amount_vnd
FROM fct_bookings f;
-- TODO: join the dimensions; one of them twice
