CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (SELECT *, unnest(generate_series(0, nights)) AS n FROM app.bookings WHERE state <> 'cancelled')
SELECT id AS booking_id, listing_id, check_in + n::INTEGER AS night, amount_vnd / nights AS amount_vnd FROM numbered;
