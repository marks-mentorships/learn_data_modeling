CREATE OR REPLACE TABLE listing_history_nulls AS
SELECT listing_id, room_type, nightly_price_vnd,
       changed_on AS valid_from,
       lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
FROM app.listing_changes;

CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT listing_id, room_type, nightly_price_vnd
FROM listing_history_nulls
WHERE valid_from <= DATE '2020-03-01'
  AND (valid_to > DATE '2020-03-01' OR valid_to IS NULL);
