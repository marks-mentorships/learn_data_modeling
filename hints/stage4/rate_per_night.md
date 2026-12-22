## Hint 1

A price per night is total money divided by total nights. That is one division, done once per group.

## Hint 2

Sum the top and the bottom before you divide. For guests, count different keys. Leave `-1` out of that count only, not out of the whole query, or its money is lost.

## Hint 3

Replace the two numbers in the query:

```sql
sum(f.amount_vnd) / sum(f.nights) AS vnd_per_night,
count(DISTINCT f.guest_key) FILTER (WHERE f.guest_key <> -1) AS guests
```
