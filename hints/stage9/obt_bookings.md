## Hint 1

Five joins or fewer, each on one key column. After each one the table must still have 400 rows.

## Hint 2

Join `dim_date` twice, once per date key, and `dim_guest` and `dim_listing_history` on their keys. Inner joins are safe now, because every fact has a match, even the unknown guests.

## Hint 3

`FROM fct_bookings f JOIN dim_date AS booked ON booked.date_key = f.booked_date_key JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key JOIN dim_guest g ON g.guest_key = f.guest_key JOIN dim_listing_history l ON l.listing_key = f.listing_key`.
