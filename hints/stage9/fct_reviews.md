## Hint 1

A review belongs to a booking. Which table already knows the guest and the listing version of every booking?

## Hint 2

Join `app.reviews` to `fct_bookings` on `booking_id` and take both keys from there. No date range is needed. Make the date key from `created_at` with `strftime`, as you did for `fct_bookings`.

## Hint 3

```sql
CREATE OR REPLACE TABLE fct_reviews AS
SELECT r.id AS review_id,
       r.booking_id,
       f.guest_key,
       f.listing_key,
       strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key,
       r.rating
FROM app.reviews r
JOIN fct_bookings f ON f.booking_id = r.booking_id;
```
