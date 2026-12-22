## Hint 1

Each listing has exactly one city, and each city has exactly one country. Two joins, and still 24 rows.

## Hint 2

Join `app.cities` on `city_id`, then `app.countries` on `country_code`. Give every table an alias, because `id` exists in more than one of them.

## Hint 3

Keep the first line of the scaffold and write the query like this:

```sql
CREATE OR REPLACE TABLE dim_listing AS
SELECT l.id AS listing_id,
       l.title,
       l.room_type,
       l.nightly_price_vnd,
       c.city_name,
       c.region,
       co.country_name
FROM app.listings l
LEFT JOIN app.cities c     ON c.id = l.city_id
LEFT JOIN app.countries co ON co.country_code = c.country_code;
```
