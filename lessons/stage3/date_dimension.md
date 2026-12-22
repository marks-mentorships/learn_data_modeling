# The date dimension

A **date dimension** is a table with one row per day. Each row describes the day: year, quarter, month, month name, day name and a weekend flag.

Later you can add things SQL cannot work out: public holidays, or the company's own fiscal year.

## Why not use date functions in every query

- Everyone gets the same definition of a weekend. It is written once.
- A day with no bookings still has a row. A report can show it with zero. In this course, 547 of the 731 days of 2019 and 2020 have no booking made on them.

## The date key

The key of this dimension is a whole number such as `20200104`. It is easy to read and it sorts correctly. It is an exception to the rule that a surrogate key has no meaning.

`strftime(d, '%Y%m%d')::INTEGER` turns a date into that number.

## Make the days

`generate_series(start, end, step)` returns one row per step. It **includes** the end. `range(start, end, step)` leaves the end **out**. For January 2020:

```sql
SELECT count(*) AS range_days
FROM range(DATE '2020-01-01', DATE '2020-01-31', INTERVAL 1 DAY);

SELECT count(*) AS series_days
FROM generate_series(DATE '2020-01-01', DATE '2020-01-31', INTERVAL 1 DAY);
```

```
┌────────────┐
│ range_days │
│   int64    │
├────────────┤
│         30 │
└────────────┘
┌─────────────┐
│ series_days │
│    int64    │
├─────────────┤
│          31 │
└─────────────┘
```

Both return TIMESTAMP values, so cast them with `::DATE`.

## Which days are the weekend

DuckDB has two functions that number the days of a week, and they disagree about Sunday.

```sql
SELECT d::DATE AS full_date,
       dayname(d) AS day_name,
       isodow(d) AS isodow,
       dayofweek(d) AS dayofweek,
       isodow(d) IN (6, 7) AS is_weekend
FROM generate_series(DATE '2020-01-03', DATE '2020-01-06', INTERVAL 1 DAY) AS t (d);
```

```
┌────────────┬──────────┬────────┬───────────┬────────────┐
│ full_date  │ day_name │ isodow │ dayofweek │ is_weekend │
│    date    │ varchar  │ int64  │   int64   │  boolean   │
├────────────┼──────────┼────────┼───────────┼────────────┤
│ 2020-01-03 │ Friday   │      5 │         5 │ false      │
│ 2020-01-04 │ Saturday │      6 │         6 │ true       │
│ 2020-01-05 │ Sunday   │      7 │         0 │ true       │
│ 2020-01-06 │ Monday   │      1 │         1 │ false      │
└────────────┴──────────┴────────┴───────────┴────────────┘
```

`isodow` runs from Monday 1 to Sunday 7. `dayofweek` runs from Sunday 0 to Saturday 6. Use `isodow(d) IN (6, 7)`.

## One row

`dim_date` has one row per day. Here is the row for 4 January 2020, the day booking 44 was made:

```sql
SELECT date_key, full_date, quarter, day_name, is_weekend
FROM dim_date
WHERE date_key = 20200104;
```

```
┌──────────┬────────────┬─────────┬──────────┬────────────┐
│ date_key │ full_date  │ quarter │ day_name │ is_weekend │
│  int32   │    date    │  int64  │ varchar  │  boolean   │
├──────────┼────────────┼─────────┼──────────┼────────────┤
│ 20200104 │ 2020-01-04 │       1 │ Saturday │ true       │
└──────────┴────────────┴─────────┴──────────┴────────────┘
```

## One table, two roles

A booking has two dates: the day it was made and the check-in day. You do not build two date tables. You join `dim_date` twice and give each copy an alias. This is a **role-playing dimension**: one table, two roles.

![fct_bookings row 44 has booked_date_key 20200104 and check_in_date_key 20200114. Each has its own arrow into the one dim_date table: the first finds a Saturday, the second a Tuesday.](../../images/stage3/date_dimension/01_two_roles.png)

```sql
SELECT f.booking_id,
       booked.full_date   AS booked_on,
       booked.day_name    AS booked_day,
       check_in.full_date AS check_in_on,
       check_in.day_name  AS check_in_day
FROM fct_bookings f
JOIN dim_date AS booked   ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key
WHERE f.booking_id = 44;
```

```
┌────────────┬────────────┬────────────┬─────────────┬──────────────┐
│ booking_id │ booked_on  │ booked_day │ check_in_on │ check_in_day │
│   int32    │    date    │  varchar   │    date     │   varchar    │
├────────────┼────────────┼────────────┼─────────────┼──────────────┤
│         44 │ 2020-01-04 │ Saturday   │ 2020-01-14  │ Tuesday      │
└────────────┴────────────┴────────────┴─────────────┴──────────────┘
```

Notice that the same booking is a weekend booking and a weekday stay. Which answer you get depends on the key you join on.

## Common mistakes

- **Using `range` for the days.** The last day is missing.
- **Using `dayofweek` with `IN (6, 7)`.** Sunday is 0 there, so Sundays are not marked.
- **Joining `dim_date` once when the question has two dates.** Both columns then describe the same day.

Press `n` to move on.
