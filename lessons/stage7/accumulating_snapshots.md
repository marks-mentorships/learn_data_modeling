# Accumulating snapshots

## A process with steps

A booking goes through steps: booked, confirmed, checked in, checked out. Some bookings are cancelled instead.

The questions about a process are different. How long does it take to confirm a booking? How many bookings get as far as check-in?

The app records each step as one row in `app.booking_events`. These are the events of booking 44:

```sql
SELECT event, happened_at
FROM app.booking_events
WHERE booking_id = 44
ORDER BY happened_at;
```

```
┌─────────────┬─────────────────────┐
│    event    │     happened_at     │
│   varchar   │      timestamp      │
├─────────────┼─────────────────────┤
│ booked      │ 2020-01-04 10:30:00 │
│ confirmed   │ 2020-01-04 11:30:00 │
│ checked_in  │ 2020-01-14 17:47:00 │
│ checked_out │ 2020-01-15 11:46:00 │
└─────────────┴─────────────────────┘
```

One way to get the time between two steps is to join this table to itself, once per step. That gets long, and an inner join drops bookings that never reached the step.

## One row that fills up

An **accumulating snapshot** has one row per thing that goes through the process. Here it is one row per booking, with one date column per step. Such a step is called a **milestone**.

A milestone that has not happened is NULL. When it happens, the row is **updated**. Transaction facts and periodic snapshots are different: you only add rows to them.

In the next exercise you do not run an update. You rebuild the whole table from the events, and the result is the same.

![The row of booking 44 drawn on three days. On January 4 it has the booked and confirmed dates. On January 14 the check-in date is added, and on January 15 the check-out date. The cancelled cell stays empty. Booking 45 was cancelled, so it has only a booked date and a cancelled date, and its three middle cells stay empty.](../../images/stage7/accumulating_snapshots/01_row_fills_up.png)

## From events to columns

An aggregate with `FILTER` looks at some rows only. So one `GROUP BY` can make one column per event:

```sql
SELECT booking_id,
       min(happened_at) FILTER (WHERE event = 'booked')::DATE    AS booked_on,
       min(happened_at) FILTER (WHERE event = 'confirmed')::DATE AS confirmed_on
FROM app.booking_events
WHERE booking_id IN (7, 44, 45)
GROUP BY booking_id
ORDER BY booking_id;
```

```
┌────────────┬────────────┬──────────────┐
│ booking_id │ booked_on  │ confirmed_on │
│   int32    │    date    │     date     │
├────────────┼────────────┼──────────────┤
│          7 │ 2019-11-21 │ 2019-11-22   │
│         44 │ 2020-01-04 │ 2020-01-04   │
│         45 │ 2020-01-08 │ NULL         │
└────────────┴────────────┴──────────────┘
```

Booking 45 was never confirmed, so it gets NULL. It keeps its row.

## Why `min`

The app saved "confirmed" twice for 9 bookings. Booking 7 is one of them:

```sql
SELECT happened_at, event
FROM app.booking_events
WHERE booking_id = 7 AND event = 'confirmed'
ORDER BY happened_at;
```

```
┌─────────────────────┬───────────┐
│     happened_at     │   event   │
│      timestamp      │  varchar  │
├─────────────────────┼───────────┤
│ 2019-11-22 15:03:00 │ confirmed │
│ 2019-11-23 21:03:00 │ confirmed │
└─────────────────────┴───────────┘
```

The first one is when it happened. `min` picks it. `max` would move the confirmation one day later.

## Time between steps

The time between two milestones is a **lag**, and it is a measure. `date_diff('day', booked_on, confirmed_on)` counts the days. It is NULL while one of the two dates is missing.

## Worked example

In the next exercise you build `fct_booking_lifecycle`. These are two of its rows:

```sql
SELECT booking_id, booked_on, confirmed_on, checked_in_on, checked_out_on, cancelled_on, days_to_confirm
FROM fct_booking_lifecycle
WHERE booking_id IN (44, 45)
ORDER BY booking_id;
```

```
┌────────────┬────────────┬──────────────┬───────────────┬────────────────┬──────────────┬─────────────────┐
│ booking_id │ booked_on  │ confirmed_on │ checked_in_on │ checked_out_on │ cancelled_on │ days_to_confirm │
│   int32    │    date    │     date     │     date      │      date      │     date     │      int64      │
├────────────┼────────────┼──────────────┼───────────────┼────────────────┼──────────────┼─────────────────┤
│         44 │ 2020-01-04 │ 2020-01-04   │ 2020-01-14    │ 2020-01-15     │ NULL         │               0 │
│         45 │ 2020-01-08 │ NULL         │ NULL          │ NULL           │ 2020-01-09   │            NULL │
└────────────┴────────────┴──────────────┴───────────────┴────────────────┴──────────────┴─────────────────┘
```

NULL means the step has not happened: not yet, or never. Booking 45 is cancelled, so it will never be checked in.

`count(column)` skips NULL. So one query shows how many bookings reached each step:

```sql
SELECT count(*)              AS booked,
       count(confirmed_on)   AS confirmed,
       count(checked_in_on)  AS checked_in,
       count(checked_out_on) AS checked_out,
       count(cancelled_on)   AS cancelled
FROM fct_booking_lifecycle;
```

```
┌────────┬───────────┬────────────┬─────────────┬───────────┐
│ booked │ confirmed │ checked_in │ checked_out │ cancelled │
│ int64  │   int64   │   int64    │    int64    │   int64   │
├────────┼───────────┼────────────┼─────────────┼───────────┤
│    400 │       343 │        316 │         310 │        50 │
└────────┴───────────┴────────────┴─────────────┴───────────┘
```

`avg` skips NULL too:

```sql
SELECT count(days_to_confirm) AS confirmed_bookings,
       round(avg(days_to_confirm), 2) AS avg_days_to_confirm
FROM fct_booking_lifecycle;
```

```
┌────────────────────┬─────────────────────┐
│ confirmed_bookings │ avg_days_to_confirm │
│       int64        │       double        │
├────────────────────┼─────────────────────┤
│                343 │                1.02 │
└────────────────────┴─────────────────────┘
```

The average covers the 343 confirmed bookings only. A booking that still waits does not pull it up or down.

## The three kinds of fact table

| Kind | One row is | Are rows updated? | Typical question |
| --- | --- | --- | --- |
| Transaction | one event | no | How much money came in during March? |
| Periodic snapshot | one thing in one period | no | How full was each listing in March? |
| Accumulating snapshot | one thing and all its steps | yes | How long does confirmation take? |

## Common mistakes

- **Joining the events table to itself with an inner join.** Bookings without that step disappear.
- **Using `max`, or a plain join, on repeated events.** You get the wrong date, or two rows for one booking.
- **Filling a NULL date with a made-up date, or a NULL lag with 0.** The step did not happen. A 0 would pull the average down.
- **Reading `avg(days_to_confirm)` as an average of all bookings.** It covers confirmed bookings only.

Press `n` to move on.
