## Hint 1

Everything you need is already in `app.bookings`. A join to `app.users` adds nothing and can drop rows.

## Hint 2

Remove the join and rename the columns. `created_at::DATE` gives the day. Add the three guest counts together.

## Hint 3

Select from `app.bookings` only:

```sql
CREATE OR REPLACE TABLE fct_bookings AS
SELECT id               AS booking_id,
       user_id          AS guest_id,
       listing_id,
       created_at::DATE AS booked_on,
       check_in         AS check_in_on,
       platform,
       state,
       nights,
       adults + children + babies AS guests,
       amount_vnd
FROM app.bookings;
```
