## Hint 1

Run the scaffold and look at which listings come back. What do the missing ones have in `valid_to`?

## Hint 2

Split `BETWEEN` into two tests. `valid_from` must be on or before the day. The day must be earlier than `valid_to`. The second test must also accept `valid_to IS NULL`.

## Hint 3

Change the `WHERE` clause of the last statement. Mind the brackets around the `OR`.

```sql
WHERE valid_from <= DATE '2020-03-01'
  AND (valid_to > DATE '2020-03-01' OR valid_to IS NULL);
```
