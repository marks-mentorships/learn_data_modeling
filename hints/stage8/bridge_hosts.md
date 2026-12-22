## Hint 1

A share of 60 means 60 out of 100. Multiply every amount by the host's part before you add it up.

## Hint 2

Give the bridge a `weight` column made from `share_pct`. In DuckDB `60 / 100` is `0.6`. (In some other databases it is 0, because both are whole numbers.) Then use `weight` inside the `sum`.

## Hint 3

In the bridge, select:

```sql
share_pct / 100 AS weight
```

In `host_revenue`, change the sum to:

```sql
sum(f.amount_vnd * x.weight) AS revenue_vnd
```
