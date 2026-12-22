# What is dimensional modeling?

A homestay app saves each booking as one small row. That is good for the app. It is slow to work with and easy to get wrong when somebody asks a question about all bookings.

## The app database is built for the app

A guest books a home. The app inserts one row into `bookings`. The insert is small and fast.

The facts about that booking live in several tables: `bookings`, `users`, `listings`, `cities` and `countries`. Each fact is stored once. When a host renames a home, the app changes one row.

## A question needs the opposite

Somebody asks: "What is the revenue per city?" The database must read every booking. It must join four tables: `bookings`, `listings`, `cities` and `countries`. It does this every time, for every person who asks. Each person writes the joins again.

## A dimensional model

A **dimensional model** is a copy of the same data, arranged so that questions are short to write and hard to get wrong. The method comes from Ralph Kimball.

It has two kinds of table:

- A **fact table** says what happened, with numbers. For example, one row per booking.
- A **dimension** says who, what, where or when. For example, one row per guest.

![On the left, booking 44 is spread over the app tables bookings, users, listings, cities and countries. On the right, the same booking is one row of fct_bookings, joined to dim_guest, dim_listing_history and dim_date.](../../images/stage0/what_is_modeling/01_app_to_star.png)

## What you will build

The picture on the right is a **star schema**: one fact table in the middle and its dimensions around it.

- `fct_bookings`: one row per booking.
- `dim_guest`: one row per guest.
- `dim_listing_history`: one row per version of a listing, so old prices are not lost.
- `dim_date`: one row per calendar day.

You do not build it in one step. You start with simpler tables and improve them stage by stage.

## Where modeling sits

The data moves in this order:

1. **App database.** The app writes bookings here.
2. **Ingestion.** A job copies the app tables to a place made for analysis.
3. **The model.** SQL turns the copy into fact tables and dimensions. This is what you do in this course.
4. **Dashboards.** People read numbers from the model.

In this course, step 2 is already done. The copy is in CSV files, and you read it from the schema `app`.

## Worked example: booking 44

Booking 44 was made on 2020-01-04, a Saturday. Here it is in the app:

```sql
SELECT id, user_id, listing_id, created_at, nights, amount_vnd
FROM app.bookings
WHERE id = 44;
```

```
┌───────┬─────────┬────────────┬─────────────────────┬────────┬────────────┐
│  id   │ user_id │ listing_id │     created_at      │ nights │ amount_vnd │
│ int32 │  int32  │   int32    │      timestamp      │ int32  │   int64    │
├───────┼─────────┼────────────┼─────────────────────┼────────┼────────────┤
│    44 │       5 │          2 │ 2020-01-04 10:30:00 │      1 │    1500000 │
└───────┴─────────┴────────────┴─────────────────────┴────────┴────────────┘
```

The row holds ids, not names. You want to say "a guest from Singapore booked a home in Hanoi". Start with the user:

```sql
SELECT id, full_name, country_code
FROM app.users
WHERE id = 5;
```

```
┌───────┬───────────┬──────────────┐
│  id   │ full_name │ country_code │
│ int32 │  varchar  │   varchar    │
├───────┼───────────┼──────────────┤
│     5 │ Jia Koh   │ SG           │
└───────┴───────────┴──────────────┘
```

`SG` is a code. Look up the country:

```sql
SELECT country_code, country_name
FROM app.countries
WHERE country_code = 'SG';
```

```
┌──────────────┬──────────────┐
│ country_code │ country_name │
│   varchar    │   varchar    │
├──────────────┼──────────────┤
│ SG           │ Singapore    │
└──────────────┴──────────────┘
```

Now the home. Look up listing 2:

```sql
SELECT id, title, city_id
FROM app.listings
WHERE id = 2;
```

```
┌───────┬──────────────────┬─────────┐
│  id   │      title       │ city_id │
│ int32 │     varchar      │  int32  │
├───────┼──────────────────┼─────────┤
│     2 │ Lake View Studio │       1 │
└───────┴──────────────────┴─────────┘
```

Then city 1:

```sql
SELECT id, city_name, country_code
FROM app.cities
WHERE id = 1;
```

```
┌───────┬───────────┬──────────────┐
│  id   │ city_name │ country_code │
│ int32 │  varchar  │   varchar    │
├───────┼───────────┼──────────────┤
│     1 │ Hanoi     │ VN           │
└───────┴───────────┴──────────────┘
```

Four lookups after the booking row, for one sentence about one booking. In the model, `dim_guest` already holds the country name and the listing dimension already holds the city name.

## Common mistakes

- **Asking the app tables every time.** Each person writes the same joins again, and each person can get them wrong.
- **Thinking the model replaces the app database.** It is a copy. The app keeps its own tables.
- **Putting names in the fact table and nothing else.** The fact table holds what happened. The descriptions live in the dimensions.

Press `n` to move on.
