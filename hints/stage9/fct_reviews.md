## Hint 1

A review belongs to a booking, and `fct_bookings` already knows the guest and the listing version of every booking.

## Hint 2

Join `app.reviews` to `fct_bookings` on `booking_id` and take both keys from there. No date range is needed.

## Hint 3

`CREATE OR REPLACE TABLE fct_reviews AS SELECT r.id AS review_id, r.booking_id, f.guest_key, f.listing_key, strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key, r.rating FROM app.reviews r JOIN fct_bookings f ON f.booking_id = r.booking_id;`
