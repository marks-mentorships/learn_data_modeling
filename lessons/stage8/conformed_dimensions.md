# Conformed dimensions

The app now records support tickets. To compare tickets with bookings safely, both must describe guests, listings and days in the same way.

## One dimension, many facts

Each booking has a guest, a listing and a day. So does each ticket. Both facts can point at the same `dim_guest`, `dim_listing_history` and `dim_date`.

A dimension that several facts share, with the same keys and the same meaning, is a **conformed** dimension. A city in the bookings report is then the same city in the tickets report.

## What goes wrong without it

Imagine two teams that each keep their own city list. One writes `HCMC`. The other writes `Ho Chi Minh City`. To the database these are two different texts. The two numbers never meet in one report, and no error tells you.

## The bus matrix

A **bus matrix** is a table with business processes as rows and dimensions as columns. A mark shows that a process can be described by that dimension. Draw it before you build.

![A bus matrix. Rows are bookings, tickets, payments and reviews. Columns are dim_date, dim_guest and dim_listing_history. Bookings and tickets are marked in all three columns and highlighted. Payments and reviews have a date, and reach guest and listing through their booking.](../../images/stage8/conformed_dimensions/01_bus_matrix.png)

`app.payments` and `app.reviews` hold a `booking_id`, not a guest or a listing. A fact built on them takes both from the booking.

Read the matrix by column. Two processes can be compared by anything that both have a mark under. Bookings and tickets can be compared by date, by guest and by listing. The city is an attribute of the listing, so they can be compared by city too. `via booking` counts too, once the fact has taken the key from its booking.

## Drill across

To **drill across** is to compare two facts in three steps:

1. Summarize one fact to a grain, such as one row per city.
2. Summarize the other fact to the same grain.
3. Join the two results.

You did this in Stage 4 to avoid a fan-out. Never join the two facts to each other row by row.

Here is June 2020, one row per city. This example reads the app's tables, so it has no surrogate keys.

```sql
WITH b AS (
  SELECT c.city_name, count(*) AS bookings
  FROM app.bookings b
  JOIN app.listings l ON l.id = b.listing_id
  JOIN app.cities c   ON c.id = l.city_id
  WHERE b.created_at >= DATE '2020-06-01' AND b.created_at < DATE '2020-07-01'
  GROUP BY c.city_name
), t AS (
  SELECT c.city_name, count(*) AS tickets
  FROM app.tickets t
  JOIN app.listings l ON l.id = t.listing_id
  JOIN app.cities c   ON c.id = l.city_id
  WHERE t.opened_at >= DATE '2020-06-01' AND t.opened_at < DATE '2020-07-01'
  GROUP BY c.city_name
)
SELECT city_name, b.bookings, t.tickets
FROM b
FULL JOIN t USING (city_name)
ORDER BY city_name;
```

```
┌──────────────────┬──────────┬─────────┐
│    city_name     │ bookings │ tickets │
│     varchar      │  int64   │  int64  │
├──────────────────┼──────────┼─────────┤
│ Da Lat           │       12 │       2 │
│ Da Nang          │        6 │       1 │
│ Hanoi            │       16 │       1 │
│ Ho Chi Minh City │        6 │       4 │
│ Hoi An           │       14 │       2 │
│ Singapore        │     NULL │       2 │
└──────────────────┴──────────┴─────────┘
```

## Use a full join

Look at Singapore. It has 2 tickets and no bookings in June. A `LEFT JOIN` from the bookings would drop it, and those 2 tickets would be gone.

`FULL JOIN` keeps the rows of both sides. `USING (city_name)` joins on that column and gives you one `city_name` column, filled from whichever side has the row.

The missing side is NULL. `coalesce(b.bookings, 0)` turns it into 0.

## Ratios last

Divide after the join, when both counts stand next to each other. `nullif(b.bookings, 0)` returns NULL when the value is 0, so you never divide by zero. Replace the final `SELECT` of the query above with this one:

```sql
SELECT city_name,
       coalesce(b.bookings, 0) AS bookings,
       coalesce(t.tickets, 0)  AS tickets,
       round(coalesce(t.tickets, 0) / nullif(b.bookings, 0), 2) AS tickets_per_booking
FROM b
FULL JOIN t USING (city_name)
ORDER BY city_name;
```

```
┌──────────────────┬──────────┬─────────┬─────────────────────┐
│    city_name     │ bookings │ tickets │ tickets_per_booking │
│     varchar      │  int64   │  int64  │       double        │
├──────────────────┼──────────┼─────────┼─────────────────────┤
│ Da Lat           │       12 │       2 │                0.17 │
│ Da Nang          │        6 │       1 │                0.17 │
│ Hanoi            │       16 │       1 │                0.06 │
│ Ho Chi Minh City │        6 │       4 │                0.67 │
│ Hoi An           │       14 │       2 │                0.14 │
│ Singapore        │        0 │       2 │                NULL │
└──────────────────┴──────────┴─────────┴─────────────────────┘
```

Singapore has no ratio. That is correct: there is nothing to divide by.

## Common mistakes

- **Keeping a second copy of a dimension.** The two copies drift apart, and the reports stop matching.
- **Joining fact to fact.** Every ticket repeats for every booking of the same city, and the counts blow up.
- **Using a `LEFT JOIN` to drill across.** Rows that exist only on the right side vanish.
- **Leaving the missing side NULL.** A count of nothing is 0.
- **Dividing before the join, or without `nullif`.** Summarize first, divide last. In DuckDB `10 / 0` gives `inf`, not an error.

Press `n` to move on.
