## Hint 1

Which of your tables has a row for a listing that nobody booked?

## Hint 2

Start from the current rows of `dim_listing_history`: one per listing. A listing counts as booked if **any** of its versions appears in the fact.

## Hint 3

Make a CTE with `SELECT DISTINCT h.listing_id FROM fct_bookings f JOIN dim_listing_history h ON h.listing_key = f.listing_key`. LEFT JOIN it to the current listings and count the rows without a match.
