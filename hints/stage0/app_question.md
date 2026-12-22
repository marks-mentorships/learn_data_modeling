## Hint 1

`app.listings` already gives you a `city_id`. Two more joins turn it into a city name and then a country name.

## Hint 2

Join `app.cities c ON c.id = l.city_id` and `app.countries co ON co.country_code = c.country_code`. The filter goes in `WHERE`, before the grouping.

## Hint 3

Select `c.city_name, co.country_name, sum(b.amount_vnd) AS revenue_vnd`, add `WHERE b.state = 'checked_out'`, and `GROUP BY c.city_name, co.country_name`.
