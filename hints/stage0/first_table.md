## Hint 1

You want one row per state. Which clause turns many rows into one row per value?

## Hint 2

Add `count(*) AS bookings` to the SELECT list, and `GROUP BY state` after `FROM`.

## Hint 3

Under the `CREATE OR REPLACE TABLE` line that is already there, the query is:

```sql
SELECT state,
       count(*) AS bookings
FROM app.bookings
GROUP BY state;
```
