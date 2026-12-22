## Hint 1

You need two copies of `dim_listing_history`: the version the fact points at, and the current version of the same listing.

## Hint 2

Join the first copy on `listing_key`. Join the second copy on `listing_id`, and keep only `is_current` rows there.

## Hint 3

Join the two copies like this. Take `room_type_when_booked` from `booked` and `room_type_now` from `now`, then group by both.

```sql
JOIN dim_listing_history AS booked
  ON booked.listing_key = f.listing_key
JOIN dim_listing_history AS now
  ON now.listing_id = booked.listing_id AND now.is_current
```
