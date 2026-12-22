CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (SELECT *, unnest(range(nights)) AS n FROM app.bookings WHERE state <> 'cancelled')
SELECT id AS booking_id, listing_id, check_in + n::INTEGER AS night, amount_vnd FROM numbered;
