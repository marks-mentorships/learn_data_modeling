# Fan-out: when a join repeats your numbers

A join can return more rows than the table you started with. Each extra row carries a copy of your numbers. `sum` adds every copy.

## What happens

Booking 2 costs 3,000,000 VND.

```sql
SELECT id, nights, amount_vnd
FROM app.bookings
WHERE id = 2;
```

```
┌───────┬────────┬────────────┐
│  id   │ nights │ amount_vnd │
│ int32 │ int32  │   int64    │
├───────┼────────┼────────────┤
│     2 │      2 │    3000000 │
└───────┴────────┴────────────┘
```

The guest paid it in two parts. `app.payments` has one row per payment.

```sql
SELECT booking_id, kind, amount_vnd
FROM app.payments
WHERE booking_id = 2;
```

```
┌────────────┬─────────┬────────────┐
│ booking_id │  kind   │ amount_vnd │
│   int32    │ varchar │   int64    │
├────────────┼─────────┼────────────┤
│          2 │ deposit │     900000 │
│          2 │ balance │    2100000 │
└────────────┴─────────┴────────────┘
```

Join the booking to its payments:

```sql
SELECT b.id, b.amount_vnd, p.kind, p.amount_vnd AS paid_vnd
FROM app.bookings b
JOIN app.payments p ON p.booking_id = b.id
WHERE b.id = 2;
```

```
┌───────┬────────────┬─────────┬──────────┐
│  id   │ amount_vnd │  kind   │ paid_vnd │
│ int32 │   int64    │ varchar │  int64   │
├───────┼────────────┼─────────┼──────────┤
│     2 │    3000000 │ deposit │   900000 │
│     2 │    3000000 │ balance │  2100000 │
└───────┴────────────┴─────────┴──────────┘
```

The booking now fills two rows. `amount_vnd` is on both. `sum(b.amount_vnd)` gives 6,000,000. The real number is 3,000,000. This is **fan-out**.

![Booking 2 has amount 3,000,000 and two payments, 900,000 and 2,100,000. The join writes 3,000,000 twice. The total of 6,000,000 is crossed out.](../../images/stage4/fan_out/01_booking_twice.png)

## The rule

Look at the join column in the table you join **to**.

- It is unique there (**many-to-one**): each fact row finds at most one row. The join is safe.
- It repeats there (**one-to-many**): fact rows repeat.

`booking_id` repeats in `app.payments`. So this join repeats bookings.

## How to detect it

Count the rows before and after the join. Compare the total with the total of the fact alone. First the bookings alone, then the joined result:

```sql
SELECT count(*) AS n_rows, sum(amount_vnd) AS booked_vnd
FROM app.bookings;
```

```
┌────────┬────────────┐
│ n_rows │ booked_vnd │
│ int64  │   int128   │
├────────┼────────────┤
│    400 │ 1306100000 │
└────────┴────────────┘
```

```sql
SELECT count(*) AS n_rows, sum(b.amount_vnd) AS booked_vnd
FROM app.bookings b
JOIN app.payments p ON p.booking_id = b.id;
```

```
┌────────┬────────────┐
│ n_rows │ booked_vnd │
│ int64  │   int128   │
├────────┼────────────┤
│    563 │ 1816000000 │
└────────┴────────────┘
```

400 rows became 563. The total grew by 509,900,000.

## It also hides

An inner join drops rows with no match. Bookings with no payment vanish. This query finds them. `NOT EXISTS` keeps the bookings for which the subquery finds no row.

```sql
SELECT count(*) AS unpaid, sum(amount_vnd) AS unpaid_vnd
FROM app.bookings b
WHERE NOT EXISTS (SELECT 1
FROM app.payments p
WHERE p.booking_id = b.id);
```

```
┌────────┬────────────┐
│ unpaid │ unpaid_vnd │
│ int64  │   int128   │
├────────┼────────────┤
│     33 │  131850000 │
└────────┴────────────┘
```

So the joined total is wrong in two directions. Repeats add money. Lost bookings remove money. The two can partly cancel, and then a wrong total looks close to the right one. Check row counts, not only the total.

## `SUM(DISTINCT ...)` is not a fix

`sum(DISTINCT amount_vnd)` adds each different **value** once. It does not add each booking once.

```sql
SELECT sum(amount_vnd) AS all_rows, sum(DISTINCT amount_vnd) AS distinct_amounts
FROM app.bookings;
```

```
┌────────────┬──────────────────┐
│  all_rows  │ distinct_amounts │
│   int128   │      int128      │
├────────────┼──────────────────┤
│ 1306100000 │        350750000 │
└────────────┴──────────────────┘
```

Most of the money is gone. These are four different bookings with the same amount. `SUM(DISTINCT ...)` counts 3,000,000 once for all of them.

```sql
SELECT id, amount_vnd
FROM app.bookings
WHERE id IN (2, 5, 42, 43)
ORDER BY id;
```

```
┌───────┬────────────┐
│  id   │ amount_vnd │
│ int32 │   int64    │
├───────┼────────────┤
│     2 │    3000000 │
│     5 │    3000000 │
│    42 │    3000000 │
│    43 │    3000000 │
└───────┴────────────┘
```

## The fix: aggregate first, then join

Bring the second table to the grain of the first. Here that means one row per booking. Then join.

```sql
WITH paid AS (SELECT booking_id, sum(amount_vnd) AS paid_vnd
FROM app.payments
GROUP BY booking_id)
SELECT b.id, b.amount_vnd, paid.paid_vnd
FROM app.bookings b LEFT JOIN paid ON paid.booking_id = b.id
WHERE b.id = 2;
```

```
┌───────┬────────────┬──────────┐
│  id   │ amount_vnd │ paid_vnd │
│ int32 │   int64    │  int128  │
├───────┼────────────┼──────────┤
│     2 │    3000000 │  3000000 │
└───────┴────────────┴──────────┘
```

One booking, one row. A `LEFT JOIN` also keeps the bookings with no payment.

## Two facts through one dimension

The same trap appears with two fact tables. Listing 21 has 3 bookings and 3 support tickets. Join both on the listing:

```sql
SELECT b.id AS booking_id, b.amount_vnd, t.id AS ticket_id
FROM app.bookings b
JOIN app.tickets t ON t.listing_id = b.listing_id
WHERE b.listing_id = 21
ORDER BY booking_id, ticket_id;
```

```
┌────────────┬────────────┬───────────┐
│ booking_id │ amount_vnd │ ticket_id │
│   int32    │   int64    │   int32   │
├────────────┼────────────┼───────────┤
│         46 │    6600000 │        32 │
│         46 │    6600000 │        64 │
│         46 │    6600000 │        66 │
│        196 │    2200000 │        32 │
│        196 │    2200000 │        64 │
│        196 │    2200000 │        66 │
│        374 │    6600000 │        32 │
│        374 │    6600000 │        64 │
│        374 │    6600000 │        66 │
└────────────┴────────────┴───────────┘
```

3 bookings x 3 tickets = 9 rows. Each amount is there three times. Each ticket is there three times. This is also called a **chasm trap**. A busy listing is worse: 31 bookings and 4 tickets make 124 rows.

The fix is the same. Summarize each fact to one row per listing. Then join the two summaries.

## Common mistakes

- **Trusting a query because it runs.** Fan-out gives no error.
- **Fixing it with `DISTINCT`.** It can hide the repeats in a count, but it breaks a sum.
- **Using an inner join after aggregating.** Rows with no match still disappear. Use `LEFT JOIN`.
- **Joining two facts to each other.** Aggregate each one first.

Press `n` to move on.
