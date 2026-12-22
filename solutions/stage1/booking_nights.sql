-- one row per booking and night
CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (
  SELECT id, listing_id, check_in, nights, amount_vnd,
         unnest(range(nights)) AS n
  FROM app.bookings
  WHERE state <> 'cancelled'
)
SELECT id                    AS booking_id,
       listing_id,
       check_in + n::INTEGER AS night,
       amount_vnd / nights   AS amount_vnd
FROM numbered;
