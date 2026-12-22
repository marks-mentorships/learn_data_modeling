-- Exercise: a second fact table
--
-- Goal: support tickets, connected to the same dimensions as bookings.
--
-- dim_guest, dim_date and dim_listing_history exist already.
--
-- Task:
--   Create the table fct_tickets with one row per ticket and the columns
--     ticket_id         app.tickets.id
--     guest_key         from dim_guest, -1 when unknown
--     listing_key       the version of the listing valid on the day of opened_at
--     opened_date_key   the day of opened_at, such as 20200104
--     topic
--
-- Check it: press v. Expect 70 rows, 2 of them with guest_key -1.

-- one row per ticket
CREATE OR REPLACE TABLE fct_tickets AS
SELECT id         AS ticket_id,
       user_id    AS guest_key,
       listing_id AS listing_key,
       topic
FROM app.tickets;
-- TODO: these are the app's ids, not the keys of your dimensions
