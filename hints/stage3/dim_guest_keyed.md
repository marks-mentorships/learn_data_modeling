## Hint 1

A window function can number the rows 1, 2, 3 with no gaps. The unknown guest is not in `app.users`, so you must add that row to the result yourself.

## Hint 2

Use `row_number()` and order it by `email`. To put one more row under a query result, use `UNION ALL` with a `SELECT` of four fixed values.

## Hint 3

Replace the `u.id AS guest_key` line with:

```sql
row_number() OVER (ORDER BY u.email) AS guest_key,
```

Remove the `;` after the join, and add this under it:

```sql
UNION ALL
SELECT -1, NULL, 'Unknown', 'Unknown';
```
