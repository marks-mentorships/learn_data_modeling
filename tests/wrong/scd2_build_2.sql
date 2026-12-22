-- one row per listing and version
CREATE OR REPLACE TABLE dim_listing_history AS
WITH versions AS (
  SELECT listing_id,
         room_type,
         nightly_price_vnd,
         changed_on AS valid_from,
         lead(changed_on, 1, DATE '9999-12-31')
           OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
  FROM app.listing_changes
)
SELECT row_number() OVER (ORDER BY v.valid_from, v.listing_id) AS listing_key,
       v.listing_id,
       l.title,
       c.city_name,
       c.region,
       v.room_type,
       v.nightly_price_vnd,
       v.valid_from,
       v.valid_to,
       v.valid_to = DATE '9999-12-31' AS is_current
FROM versions v
JOIN app.listings l ON l.id = v.listing_id
JOIN app.cities c   ON c.id = l.city_id;
