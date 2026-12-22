## Hint 1

Each listing has exactly one city, and each city has exactly one country. Two joins, and still 24 rows.

## Hint 2

Join `app.cities` on `city_id`, then `app.countries` on `country_code`. Give every table an alias, because `id` exists in more than one of them.

## Hint 3

`FROM app.listings l LEFT JOIN app.cities c ON c.id = l.city_id LEFT JOIN app.countries co ON co.country_code = c.country_code`, and add `c.city_name, c.region, co.country_name` to the SELECT list.
