CREATE OR REPLACE TABLE dim_listing_history AS
SELECT row_number() OVER (ORDER BY c.listing_id, changed_on) AS listing_key, c.listing_id, l.title, ci.city_name, ci.region, c.room_type, c.nightly_price_vnd,
  changed_on AS valid_from, coalesce(lead(changed_on) OVER w - 1, DATE '9999-12-31') AS valid_to, lead(changed_on) OVER w IS NULL AS is_current
FROM app.listing_changes c JOIN app.listings l ON l.id = c.listing_id JOIN app.cities ci ON ci.id = l.city_id
WINDOW w AS (PARTITION BY c.listing_id ORDER BY changed_on);
