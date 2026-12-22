## Hint 1

Two statements, one for each kind of row: listings you already have, and listings you have not seen before.

## Hint 2

`UPDATE dim_listing SET ... FROM incoming WHERE` the ids match. For the insert, keep only ids that are `NOT IN (SELECT listing_id FROM dim_listing)`. That also makes the second run safe.

## Hint 3

```sql
UPDATE dim_listing
SET room_type         = incoming.room_type,
    nightly_price_vnd = incoming.nightly_price_vnd
FROM incoming
WHERE incoming.listing_id = dim_listing.listing_id;

INSERT INTO dim_listing
SELECT listing_id, title, room_type, nightly_price_vnd, city_name, region, country_name
FROM incoming
WHERE listing_id NOT IN (SELECT listing_id FROM dim_listing);
```
