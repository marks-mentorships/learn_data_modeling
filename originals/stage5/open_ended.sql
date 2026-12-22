-- Exercise: a history table with NULL ends
--
-- Goal: another team's history table uses NULL as valid_to for the current
-- version. Read the prices of one day from it.
--
-- Task:
--   Create the table prices_on_2020_03_01 with one row per listing: the
--   version that was valid on 2020-03-01, with the columns
--     listing_id
--     room_type
--     nightly_price_vnd
--   Read from listing_history_nulls, which is created below. Leave that
--   statement as it is. A version is valid from valid_from up to, but not
--   including, valid_to.
--
-- Check it: press v. Expect 24 rows. Listing 5 changed on exactly that day.

CREATE OR REPLACE TABLE listing_history_nulls AS
SELECT listing_id, room_type, nightly_price_vnd,
       changed_on AS valid_from,
       lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
FROM app.listing_changes;

CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT listing_id, room_type, nightly_price_vnd
FROM listing_history_nulls
WHERE DATE '2020-03-01' BETWEEN valid_from AND valid_to;
-- TODO: most listings are missing, and one shows the wrong version
