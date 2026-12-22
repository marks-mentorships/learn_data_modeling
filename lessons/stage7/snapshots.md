# Transactions and periodic snapshots

A **fact table** can have three different shapes. This lesson shows two of them. The next lesson shows the third.

## Transaction fact

A **transaction fact** has one row per event. The row is written once, when the event happens.

`fct_bookings` is one: one row per booking. (Its `state` can still change. The course rebuilds the table, so `state` shows the value at the time of the copy.) `app.payments` has the same shape: one row per payment or refund.

A transaction fact is good for "how many" and "how much". How many bookings were made in March? How much money came in?

## Some questions are about a level

Two other questions sound alike:

- How full was listing 8 in March?
- How many reviews did listing 8 have at the end of March?

The second one is not about one event. It asks for a **level**: where things stood at a point in time. Your bank balance is a level. A payment into the account is an event.

## Periodic snapshot

A **periodic snapshot** has one row per thing per period. Here that is one row per listing and month.

The row exists **also when nothing happened**. A listing with no booked nights in March still has a row, with 0.

![A grid with listings 8, 12 and 23 down and January to March across. Each cell holds nights booked and reviews to date. Listing 12 has 0 nights in March but still 3 reviews to date. For listing 8, nights add up across the months to 41. Adding reviews across to 18 is crossed out, because March alone already says 11.](../../images/stage7/snapshots/01_dense_grid.png)

## Build it dense

A snapshot with a row for every pair is called **dense**. A plain `GROUP BY` does not give you that. `booking_nights` has one row per booked night, so a month without nights has nothing to group:

```sql
SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS nights_booked
FROM booking_nights
WHERE listing_id IN (8, 12, 23) AND night >= DATE '2020-03-01' AND night < DATE '2020-04-01'
GROUP BY ALL
ORDER BY listing_id;
```

```
┌─────────────┬────────────┬───────────────┐
│ month_start │ listing_id │ nights_booked │
│    date     │   int32    │     int64     │
├─────────────┼────────────┼───────────────┤
│ 2020-03-01  │          8 │            17 │
└─────────────┴────────────┴───────────────┘
```

Listings 12 and 23 are gone. So make the pairs first. `CROSS JOIN` puts every month next to every listing. Then `LEFT JOIN` the numbers, and use `coalesce` to turn NULL into 0.

This example has one month, typed by hand:

```sql
WITH months(month_start) AS (VALUES (DATE '2020-03-01')),
nights AS (
  SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS nights_booked
  FROM booking_nights
  GROUP BY ALL
)
SELECT m.month_start, l.listing_id, coalesce(n.nights_booked, 0) AS nights_booked
FROM months m
CROSS JOIN dim_listing l
LEFT JOIN nights n ON n.month_start = m.month_start AND n.listing_id = l.listing_id
WHERE l.listing_id IN (8, 12, 23)
ORDER BY l.listing_id;
```

```
┌─────────────┬────────────┬───────────────┐
│ month_start │ listing_id │ nights_booked │
│    date     │   int32    │     int64     │
├─────────────┼────────────┼───────────────┤
│ 2020-03-01  │          8 │            17 │
│ 2020-03-01  │         12 │             0 │
│ 2020-03-01  │         23 │             0 │
└─────────────┴────────────┴───────────────┘
```

## Worked example: listing 8

In the next exercise you build `fct_listing_month`. It holds the nights of each month and `reviews_to_date`: all reviews written before the next month starts. These are the first three months of listing 8:

```sql
SELECT *
FROM fct_listing_month
WHERE listing_id = 8 AND month_start < DATE '2020-04-01'
ORDER BY month_start;
```

```
┌─────────────┬────────────┬───────────────┬─────────────────┐
│ month_start │ listing_id │ nights_booked │ reviews_to_date │
│    date     │   int32    │     int64     │      int64      │
├─────────────┼────────────┼───────────────┼─────────────────┤
│ 2020-01-01  │          8 │            18 │               2 │
│ 2020-02-01  │          8 │             6 │               5 │
│ 2020-03-01  │          8 │            17 │              11 │
└─────────────┴────────────┴───────────────┴─────────────────┘
```

## Numbers you must not sum over time

Now add up both columns for the quarter:

```sql
SELECT sum(nights_booked) AS nights, sum(reviews_to_date) AS reviews_added_up
FROM fct_listing_month
WHERE listing_id = 8 AND month_start < DATE '2020-04-01';
```

```
┌────────┬──────────────────┐
│ nights │ reviews_added_up │
│ int128 │      int128      │
├────────┼──────────────────┤
│     41 │               18 │
└────────┴──────────────────┘
```

41 nights is right. Each night is in one month only.

18 reviews is wrong. At the end of March listing 8 had 11 reviews. January's 2 reviews are still inside February's 5, and February's 5 are inside March's 11.

`reviews_to_date` is **semi-additive**. You can sum it over listings, because each review belongs to one listing. You cannot sum it over months. Over time, take the **last value** of the period: March for quarter 1.

| Column | Sum over listings | Sum over months | Kind |
| --- | --- | --- | --- |
| `nights_booked` | yes | yes | additive |
| `reviews_to_date` | yes | no | semi-additive |

## Common mistakes

- **Building the snapshot from the events only.** Months with nothing get no row, and an average over months comes out too high.
- **Counting only the reviews of that month.** `reviews_to_date` also includes all earlier months.
- **Summing a level over months.** The same review is counted again and again.
- **Taking `max` over all listings for the level of a period.** That gives one listing, not the sum of all of them.

Press `n` to move on.
