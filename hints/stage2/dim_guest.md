## Hint 1

A dimension lists its members whether or not anything happened to them. Does `app.bookings` belong in this query?

## Hint 2

Start from `app.users` alone and join `app.countries` for the name. `signed_up_at::DATE` drops the time.

## Hint 3

The whole table:

```sql
CREATE OR REPLACE TABLE dim_guest AS
SELECT u.id AS guest_id,
       u.full_name,
       u.email,
       c.country_name,
       u.signed_up_at::DATE AS signed_up_on
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code;
```
