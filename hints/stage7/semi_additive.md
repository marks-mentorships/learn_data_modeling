## Hint 1

Over listings you may add `reviews_to_date`. Over months you want only one month. Which one?

## Hint 2

The last month of quarter 1 is March and of quarter 2 is June. `sum(...) FILTER (WHERE ...)` sums only some rows and leaves the nights alone.

## Hint 3

Change only the line for the reviews:

```sql
sum(reviews_to_date) FILTER (WHERE month(month_start) IN (3, 6)) AS reviews_to_date
```
