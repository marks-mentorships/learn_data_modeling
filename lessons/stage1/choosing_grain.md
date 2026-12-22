# Choosing and changing a grain

When you build a table, you choose its grain. Choose it on purpose.

## Declare it before you write SQL

Put the grain in a comment on the first line:

```sql
-- one row per booking
CREATE OR REPLACE TABLE ...
```

If you cannot finish the sentence "one row per ...", you are not ready to write the query.

![Booking 43 in the middle: 5 nights, 3,000,000 dong. An arrow up points to one total for listing 8. An arrow down points to five night rows of 600,000 each, which still add up to 3,000,000.](../../images/stage1/choosing_grain/01_coarser_finer.png)

## Go coarser

A **coarser** grain has fewer rows, and each row covers more. You get there with `GROUP BY`.

`app.payments` has one row per payment. Booking 2 has two of them:

```sql
SELECT booking_id, amount_vnd, kind
FROM app.payments
WHERE booking_id <= 3
ORDER BY booking_id, id;
```

```
┌────────────┬────────────┬─────────┐
│ booking_id │ amount_vnd │  kind   │
│   int32    │   int64    │ varchar │
├────────────┼────────────┼─────────┤
│          1 │     800000 │ full    │
│          2 │     900000 │ deposit │
│          2 │    2100000 │ balance │
│          3 │    1350000 │ deposit │
│          3 │    3150000 │ balance │
└────────────┴────────────┴─────────┘
```

Group by the booking to get one row per booking:

```sql
SELECT booking_id, count(*) AS payments, sum(amount_vnd) AS received_vnd
FROM app.payments
WHERE booking_id <= 3
GROUP BY booking_id
ORDER BY booking_id;
```

```
┌────────────┬──────────┬──────────────┐
│ booking_id │ payments │ received_vnd │
│   int32    │  int64   │    int128    │
├────────────┼──────────┼──────────────┤
│          1 │        1 │       800000 │
│          2 │        2 │      3000000 │
│          3 │        2 │      4500000 │
└────────────┴──────────┴──────────────┘
```

You lose detail. From this result you can no longer ask which part of booking 2 was the deposit.

## Go finer

A **finer** grain has more rows. You get there by splitting a row. A 5-night booking becomes 5 rows, one per night.

The numbers must be **allocated**: each new row gets its part of the amount. Booking 43 is 3,000,000 dong for 5 nights, so each night gets 600,000. The total stays the same.

Two tools do the split. `range(5)` makes the list 0, 1, 2, 3, 4. `unnest` turns a list into rows.

```sql
WITH numbered AS (
  SELECT id, check_in, nights, amount_vnd,
         unnest(range(nights)) AS n
  FROM app.bookings
  WHERE id = 43
)
SELECT id AS booking_id,
       check_in + n::INTEGER AS night,
       amount_vnd / nights AS amount_vnd
FROM numbered
ORDER BY night;
```

```
┌────────────┬────────────┬────────────┐
│ booking_id │   night    │ amount_vnd │
│   int32    │    date    │   double   │
├────────────┼────────────┼────────────┤
│         43 │ 2020-01-13 │   600000.0 │
│         43 │ 2020-01-14 │   600000.0 │
│         43 │ 2020-01-15 │   600000.0 │
│         43 │ 2020-01-16 │   600000.0 │
│         43 │ 2020-01-17 │   600000.0 │
└────────────┴────────────┴────────────┘
```

`n` is a `BIGINT`, so cast it with `::INTEGER` before you add it to a date. `/` returns a decimal number, which is why you see `600000.0`.

## Pick the finest grain that is recorded

The app records each payment, so keep one row per payment if you can. You can always sum up later. You cannot split a sum back into the rows it came from.

Splitting into nights is different. The app does not record an amount per night. The equal split is a rule that you choose, so write it down.

## Keep the rows with nothing

Some bookings have no payment. Booking 16 is one. A table with one row per booking still needs a row for it, with 0.

`GROUP BY` on `app.payments` cannot make that row, because there is nothing to group. It returns 367 rows for 400 bookings.

So start `FROM` the table that defines the grain, and `LEFT JOIN` the rest. A `LEFT JOIN` keeps every row of the first table and puts NULL where there is no match.

```sql
SELECT b.id AS booking_id,
       count(*) AS count_star,
       count(p.id) AS count_payment_id
FROM app.bookings b
LEFT JOIN app.payments p ON p.booking_id = b.id
WHERE b.id IN (2, 16)
GROUP BY b.id
ORDER BY b.id;
```

```
┌────────────┬────────────┬──────────────────┐
│ booking_id │ count_star │ count_payment_id │
│   int32    │   int64    │      int64       │
├────────────┼────────────┼──────────────────┤
│          2 │          2 │                2 │
│         16 │          1 │                0 │
└────────────┴────────────┴──────────────────┘
```

`count(*)` counts rows, so booking 16 gets 1. `count(p.id)` skips NULL, so it gets 0.

## One grain per table

Never mix booking rows with monthly totals in one table. Somebody will sum the column, and every booking will be counted twice.

## Common mistakes

- **Starting from the detail table.** Bookings with no payment disappear.
- **Using `count(*)` after a `LEFT JOIN`.** A booking with nothing is counted as 1.
- **Leaving NULL where you mean 0.** `sum` of no values is NULL. `coalesce(x, 0)` turns NULL into 0.
- **Copying the full amount to every night.** The total grows with each night.
- **Counting the check-out day as a night.** A 5-night stay from 2020-01-13 ends with the night of 2020-01-17.

Press `n` to move on.
