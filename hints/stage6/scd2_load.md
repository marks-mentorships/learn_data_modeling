## Hint 1

Do the closing first. After it, "listings with no current row" is exactly the list you must insert: the three you closed, and the new one.

## Hint 2

The update joins `incoming` to current rows and tests both columns with `IS DISTINCT FROM`. The insert uses `NOT EXISTS (... h.listing_id = i.listing_id AND h.is_current)`. Keys start at `(SELECT max(listing_key) FROM dim_listing_history)`.

## Hint 3

`UPDATE dim_listing_history AS h SET valid_to = DATE '2020-07-01', is_current = false FROM incoming i WHERE i.listing_id = h.listing_id AND h.is_current AND (i.room_type IS DISTINCT FROM h.room_type OR i.nightly_price_vnd IS DISTINCT FROM h.nightly_price_vnd);` Then insert `(SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (ORDER BY i.listing_id)` and the other nine columns from `incoming i` where no current row exists.
