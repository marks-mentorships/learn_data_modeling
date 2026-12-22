## Hint 1

A share of 60 means 60 out of 100. Multiply every amount by the host's part before you add it up.

## Hint 2

In DuckDB `60 / 100` is `0.6`, so `share_pct / 100 AS weight` is enough. (In some other databases it is 0, because both are whole numbers.)

## Hint 3

Add `share_pct / 100 AS weight` to the bridge, and change the sum to `sum(f.amount_vnd * x.weight) AS revenue_vnd`.
