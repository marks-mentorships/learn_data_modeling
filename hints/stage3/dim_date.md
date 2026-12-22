## Hint 1

Look up what `range` does with its end value. Then add one column per line; each has a function with nearly the same name.

## Hint 2

`generate_series` includes the end date. For the weekend, `isodow` returns 6 for Saturday and 7 for Sunday.

## Hint 3

Change `range` to `generate_series`. Then add `year(full_date) AS year, quarter(full_date) AS quarter, month(full_date) AS month, monthname(full_date) AS month_name, dayname(full_date) AS day_name, isodow(full_date) IN (6, 7) AS is_weekend`.
