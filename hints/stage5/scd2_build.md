## Hint 1

The end of a version is the start of the next version of the same listing. Which window function looks at the next row?

## Hint 2

`lead(changed_on, 1, DATE '9999-12-31') OVER (PARTITION BY listing_id ORDER BY changed_on)` is `valid_to`. The key is `row_number() OVER (ORDER BY listing_id, changed_on)`.

## Hint 3

Compute `valid_to` in a CTE called `versions`. Then select from it with `row_number() OVER (ORDER BY v.listing_id, v.valid_from) AS listing_key` and `v.valid_to = DATE '9999-12-31' AS is_current`, joined to `app.listings` and `app.cities`.
