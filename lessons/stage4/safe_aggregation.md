# Numbers you can add, and numbers you cannot

You often sum a number that is already a result of a query. Some numbers survive that. Others do not.

## Additive numbers

A **measure** is **additive** when you can sum it over any dimension. `amount_vnd` and `nights` are additive. The total per month, per city or per platform adds up to the same grand total.

## Ratios are not additive

A price per night is a ratio. Take two real stays:

```sql
SELECT id, nights, amount_vnd, amount_vnd / nights AS per_night
FROM app.bookings
WHERE id IN (55, 109)
ORDER BY id;
```

```
┌───────┬────────┬────────────┬───────────┐
│  id   │ nights │ amount_vnd │ per_night │
│ int32 │ int32  │   int64    │  double   │
├───────┼────────┼────────────┼───────────┤
│    55 │      4 │    1800000 │  450000.0 │
│   109 │      1 │    1950000 │ 1950000.0 │
└───────┴────────┴────────────┴───────────┘
```

The average of the two rates is not the price of a night:

```sql
SELECT avg(amount_vnd / nights) AS average_of_rates, sum(amount_vnd) / sum(nights) AS true_rate
FROM app.bookings
WHERE id IN (55, 109);
```

```
┌──────────────────┬───────────┐
│ average_of_rates │ true_rate │
│      double      │  double   │
├──────────────────┼───────────┤
│        1200000.0 │  750000.0 │
└──────────────────┴───────────┘
```

The guests paid 3,750,000 for 5 nights. That is 750,000 per night. `avg` of the rates gives the 1-night stay the same weight as the 4-night stay.

![A 1-night stay at 1,950,000 per night and a 4-night stay at 450,000 per night. The average of the rates, 1,200,000, is crossed out. The true rate is 750,000.](../../images/stage4/safe_aggregation/01_average_of_rates.png)

The rule: keep the top and the bottom. Sum each one. Divide at the end.

## Distinct counts are not additive

`count(DISTINCT ...)` counts each value once. A guest who books in January and in March counts once in each month. In the quarter, the same guest counts once, not twice.

This query counts the known guests who booked in each month from January to March 2020. Key `-1` is the unknown guest.

```sql
SELECT d.month, count(DISTINCT f.guest_key) AS guests
FROM fct_bookings f
JOIN dim_date d ON d.date_key = f.booked_date_key
WHERE d.year = 2020 AND d.month <= 3 AND f.guest_key <> -1
GROUP BY d.month
ORDER BY d.month;
```

```
┌───────┬────────┐
│ month │ guests │
│ int64 │ int64  │
├───────┼────────┤
│     1 │     29 │
│     2 │     33 │
│     3 │     47 │
└───────┴────────┘
```

29 + 33 + 47 = 109. The real count for the quarter is 60:

```sql
SELECT count(DISTINCT f.guest_key) AS guests
FROM fct_bookings f
JOIN dim_date d ON d.date_key = f.booked_date_key
WHERE d.year = 2020 AND d.month <= 3 AND f.guest_key <> -1;
```

```
┌────────┐
│ guests │
│ int64  │
├────────┤
│     60 │
└────────┘
```

You cannot get 60 from the monthly numbers. Count again from the fact table.

## Division in DuckDB

```sql
SELECT 7 / 2 AS a, 7 // 2 AS b, 10 / 0 AS c, 10 / nullif(0, 0) AS d;
```

```
┌────────┬───────┬────────┬────────┐
│   a    │   b   │   c    │   d    │
│ double │ int32 │ double │ double │
├────────┼───────┼────────┼────────┤
│    3.5 │     3 │    inf │   NULL │
└────────┴───────┴────────┴────────┘
```

- `/` keeps the fraction. `//` is whole-number division.
- `10 / 0` gives `inf`, not an error. `inf` can slip into a report.
- `nullif(x, 0)` turns 0 into `NULL`. The result is then `NULL`. Write `a / nullif(x, 0)`.

## Count only some rows

`FILTER` limits one aggregate to the rows that pass a test. It leaves the other columns of the query alone.

```sql
SELECT count(*) AS bookings, count(*) FILTER (WHERE state = 'cancelled') AS cancelled
FROM fct_bookings;
```

```
┌──────────┬───────────┐
│ bookings │ cancelled │
│  int64   │   int64   │
├──────────┼───────────┤
│      400 │        50 │
└──────────┴───────────┘
```

`bookings` counts every row. `cancelled` counts only the cancelled ones. The next exercise and Stage 7 use `FILTER`.

## A checklist before you publish a number

1. Say the **grain**: one row per what?
2. Count the rows before and after each join.
3. Compare your total with the total of the fact table alone.
4. Is it a ratio or a distinct count? Compute it from the fact table, not from earlier results.

## Common mistakes

- **Averaging a ratio.** Use `sum(top) / sum(bottom)`.
- **Summing monthly distinct counts.** The same guest is counted again each month.
- **Using `count(column)` for "how many different".** It counts rows with a value. Use `count(DISTINCT column)`.
- **Filtering in `WHERE` when only one number needs it.** `WHERE` removes the rows from every column. `FILTER` does not.

Press `n` to move on.
