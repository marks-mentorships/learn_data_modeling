# Design a model in four steps

Someone asks for numbers. Before you write SQL, answer four questions.

## Four steps, in this order

This is Kimball's order.

1. **Pick the process.** Which event in the business do you measure?
2. **Declare the grain.** What does one row stand for?
3. **Choose the dimensions.** By what will people filter and group?
4. **Choose the measures.** Which numbers are true at that grain?

The order matters. You cannot choose dimensions or measures until you know what one row is.

![Four boxes in a row: process, grain, dimensions, measures. Under them the answers for payments: a guest pays; one row per payment; date, guest, listing version, kind; amount_vnd.](../../images/stage9/design_process/01_four_steps.png)

## A worked example: payments

The request: "How much money came in each month, and from whom?"

1. Process: a guest pays.
2. Grain: one row per payment. `app.payments` has 563 rows.
3. Dimensions: the date paid, the guest, the listing version, and the kind of payment. The kinds are `full`, `deposit`, `balance` and `refund`.
4. Measure: `amount_vnd`. Refunds are negative, so a sum gives the money kept.

Write the answers at the top of `fct_payments.sql` before any query:

```sql
-- fct_payments
-- process:    a guest pays
-- grain:      one row per payment
-- dimensions: paid date, guest, listing version, kind of payment
-- measure:    amount_vnd (refunds are negative)
```

## Reuse before you build

Ask which dimensions exist already. You have `dim_date`, `dim_guest` and `dim_listing_history`.

A payment belongs to a booking. `fct_bookings` already holds the guest key and listing key of every booking. Take the keys from there. Do not look them up a second time.

## The checks to write every time

These are the checks this course ran on your tables. Here they run on `fct_bookings`, which has one row per booking.

**The grain is unique.** No rows back means it holds.

```sql
SELECT booking_id, count(*) AS row_count
FROM fct_bookings
GROUP BY booking_id
HAVING count(*) > 1;
```

```
┌────────────┬───────────┐
│ booking_id │ row_count │
│   int32    │   int64   │
└────────────┴───────────┘
          0 rows        
```

**Every key finds its dimension.** The five counts must be equal.

```sql
SELECT count(*) AS fact_rows,
       count(g.guest_key) AS guest_found,
       count(l.listing_key) AS listing_found,
       count(booked.date_key) AS booked_found,
       count(check_in.date_key) AS check_in_found
FROM fct_bookings f
LEFT JOIN dim_guest g ON g.guest_key = f.guest_key
LEFT JOIN dim_listing_history l ON l.listing_key = f.listing_key
LEFT JOIN dim_date AS booked ON booked.date_key = f.booked_date_key
LEFT JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key;
```

```
┌───────────┬─────────────┬───────────────┬──────────────┬────────────────┐
│ fact_rows │ guest_found │ listing_found │ booked_found │ check_in_found │
│   int64   │    int64    │     int64     │    int64     │     int64      │
├───────────┼─────────────┼───────────────┼──────────────┼────────────────┤
│       400 │         400 │           400 │          400 │            400 │
└───────────┴─────────────┴───────────────┴──────────────┴────────────────┘
```

**The row count and total match the source.**

```sql
SELECT (SELECT count(*) FROM app.bookings) AS app_rows,
       (SELECT sum(amount_vnd) FROM app.bookings) AS app_total,
       count(*) AS fact_rows,
       sum(amount_vnd) AS fact_total
FROM fct_bookings;
```

```
┌──────────┬────────────┬───────────┬────────────┐
│ app_rows │ app_total  │ fact_rows │ fact_total │
│  int64   │   int128   │   int64   │   int128   │
├──────────┼────────────┼───────────┼────────────┤
│      400 │ 1306100000 │       400 │ 1306100000 │
└──────────┴────────────┴───────────┴────────────┘
```

## Where the checks go in real work

In a team, checks run automatically after each build. The tool dbt has tests named `unique`, `not_null` and `relationships` for this. `unique` covers the grain. `not_null` and `relationships` cover the keys. A count and total check is a query you write yourself.

## What comes next

You can now design and build a star. [learn_snowflake](https://github.com/marks-mentorships/learn_snowflake) is a good next course: the same ideas on a cloud warehouse. After the tool courses comes the capstone, where you build a whole pipeline.

For a portfolio, model a dataset you care about. Publish it with:

- the four answers for each fact table
- the bus matrix
- the SQL, plus the checks and their results
- one report that answers a real question

## Common mistakes

- **Starting with the source tables.** Start with the process and the question.
- **Picking measures before the grain.** A number can be right at one grain and copied at another.
- **Building a new dimension that exists already.** Two versions of one dimension give two answers.
- **Skipping the total check.** A join can lose rows without any error.

Press `n` to move on.
