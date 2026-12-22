## Hint 1

Every column you miss lives in a dimension. Add one join at a time, each on one key column. After each join the table must still have 400 rows.

## Hint 2

Join `dim_date` twice, once per date key, and give each copy its own alias. Join `dim_guest` and `dim_listing_history` on their keys. Inner joins are safe now, because every fact has a match, even the unknown guests. Rename columns in the `SELECT` with `AS`.

## Hint 3

Add `booked.full_date AS booked_on`, `booked.month_name AS booked_month_name`, `check_in.full_date AS check_in_on`, `g.country_name AS guest_country`, `l.city_name`, `l.region` and `l.room_type` to the `SELECT`. Then use these joins:

```sql
FROM fct_bookings f
JOIN dim_date AS booked      ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in    ON check_in.date_key = f.check_in_date_key
JOIN dim_guest g             ON g.guest_key = f.guest_key
JOIN dim_listing_history l   ON l.listing_key = f.listing_key;
```
