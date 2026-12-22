## Hint 1

`app.listings` already gives you a `city_id`. Two more joins turn it into a city name and then a country name.

## Hint 2

Join `app.cities c ON c.id = l.city_id` and `app.countries co ON co.country_code = c.country_code`. The filter goes in `WHERE`, before the grouping.

## Hint 3

Under the `CREATE OR REPLACE TABLE` line, finish the query like this:

```sql
SELECT c.city_name,
       co.country_name,
       sum(b.amount_vnd) AS revenue_vnd
FROM app.bookings b
JOIN app.listings l ON l.id = b.listing_id
-- add the joins to app.cities (c) and app.countries (co) from Hint 2
WHERE b.state = 'checked_out'
GROUP BY c.city_name, co.country_name;
```
