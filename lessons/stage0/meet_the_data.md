# The app tables and how checks work

## The company

The data comes from a homestay booking app. Hosts offer homes. Users book them, pay, stay, write reviews and open support tickets.

The copy was taken at the end of 2020-06-30. That day is "today" in every exercise. Money is in Vietnamese dong (VND), in whole numbers.

## The tables

There are 15 source tables. All of them are in the schema `app`, so you write `app.bookings`. The tables that you build have no prefix.

| Table | Rows | One row is |
| --- | --- | --- |
| `countries` | 5 | a country |
| `cities` | 6 | a city |
| `hosts` | 10 | a host |
| `users` | 80 | an account |
| `listings` | 24 | a listing, as it is today |
| `listings_20200701` | 24 | a listing, one day later |
| `listing_changes` | 40 | a version of a listing |
| `listing_hosts` | 30 | a listing and one of its hosts |
| `amenities` | 6 | an amenity |
| `listing_amenities` | 79 | a listing and one amenity |
| `bookings` | 400 | a booking |
| `payments` | 563 | a payment or a refund |
| `booking_events` | 1,428 | an event in a booking's life |
| `reviews` | 181 | a review of a finished stay |
| `tickets` | 70 | a support ticket |

`listings_20200701` is the export from the next day. You use it later, when you load changes.

## Open them

Keep the course open in one terminal. Open a second terminal and run:

```bash
cd ~/learn_data_modeling
source .venv/bin/activate
python play.py first_table
```

`play.py` builds the file `playground/first_table.duckdb` and starts the DuckDB shell on it. You see:

```
Tables for first_table are ready. Type .tables to list them, .quit to leave.
```

List the tables. The order of the boxes depends on how wide your terminal is.

```
.tables
```

```
────────────────────────────────────────────────── first_table ───────────────────────────────────────────────────
 ────────────────────────────────────────────────────── app ───────────────────────────────────────────────────────
┌──────────────────────┐┌───────────────────────────┐┌───────────────────────────┐┌──────────────────────┐
│       bookings       ││         listings          ││     listings_20200701     ││       tickets        │
│                      ││                           ││                           ││                      │
│ id         integer   ││ id                integer ││ id                integer ││ id         integer   │
│ user_id    integer   ││ title             varchar ││ title             varchar ││ user_id    integer   │
│ listing_id integer   ││ city_id           integer ││ city_id           integer ││ listing_id integer   │
│ created_at timestamp ││ room_type         varchar ││ room_type         varchar ││ opened_at  timestamp │
│ check_in   date      ││ nightly_price_vnd bigint  ││ nightly_price_vnd bigint  ││ topic      varchar   │
│ nights     integer   ││ created_on        date    ││ created_on        date    ││                      │
│ adults     integer   ││                           ││                           ││       70 rows        │
│ children   integer   ││          24 rows          ││          24 rows          │└──────────────────────┘
│ babies     integer   │└───────────────────────────┘└───────────────────────────┘
│ platform   varchar   │
│ state      varchar   │
│ amount_vnd bigint    │
│                      │
│       400 rows       │
└──────────────────────┘
┌────────────────────────┐┌───────────────────────────┐┌──────────────────────┐┌──────────────────────┐
│         users          ││      listing_changes      ││       payments       ││        cities        │
│                        ││                           ││                      ││                      │
│ id           integer   ││ id                integer ││ id         integer   ││ id           integer │
│ full_name    varchar   ││ listing_id        integer ││ booking_id integer   ││ city_name    varchar │
│ email        varchar   ││ changed_on        date    ││ paid_at    timestamp ││ region       varchar │
│ country_code varchar   ││ room_type         varchar ││ amount_vnd bigint    ││ country_code varchar │
│ signed_up_at timestamp ││ nightly_price_vnd bigint  ││ kind       varchar   ││                      │
│                        ││                           ││                      ││        6 rows        │
│        80 rows         ││          40 rows          ││       563 rows       │└──────────────────────┘
└────────────────────────┘└───────────────────────────┘└──────────────────────┘
┌───────────────────────┐┌──────────────────────┐┌────────────────────┐┌───────────────────┐┌──────────────────────┐
│    booking_events     ││       reviews        ││   listing_hosts    ││       hosts       ││      amenities       │
│                       ││                      ││                    ││                   ││                      │
│ id          integer   ││ id         integer   ││ listing_id integer ││ id        integer ││ id           integer │
│ booking_id  integer   ││ booking_id integer   ││ host_id    integer ││ host_name varchar ││ amenity_name varchar │
│ event       varchar   ││ rating     integer   ││ share_pct  integer ││ joined_on date    ││                      │
│ happened_at timestamp ││ created_at timestamp ││                    ││                   ││        6 rows        │
│                       ││                      ││      30 rows       ││      10 rows      │└──────────────────────┘
│       1428 rows       ││       181 rows       │└────────────────────┘└───────────────────┘
└───────────────────────┘└──────────────────────┘
┌────────────────────┐┌──────────────────────┐
│ listing_amenities  ││      countries       │
│                    ││                      │
│ listing_id integer ││ country_code varchar │
│ amenity_id integer ││ country_name varchar │
│                    ││                      │
│      79 rows       ││        5 rows        │
└────────────────────┘└──────────────────────┘
 ────────────────────────────────────────────────────── main ──────────────────────────────────────────────────────
┌───────────────────┐
│ bookings_by_state │
│                   │
│ state     varchar │
│                   │
│     400 rows      │
└───────────────────┘
```

Look at a few rows:

```sql
SELECT * FROM app.bookings LIMIT 5;
```

```
┌───────┬─────────┬────────────┬─────────────────────┬────────────┬────────┬────────┬──────────┬────────┬──────────┬─────────────┬────────────┐
│  id   │ user_id │ listing_id │     created_at      │  check_in  │ nights │ adults │ children │ babies │ platform │    state    │ amount_vnd │
│ int32 │  int32  │   int32    │      timestamp      │    date    │ int32  │ int32  │  int32   │ int32  │ varchar  │   varchar   │   int64    │
├───────┼─────────┼────────────┼─────────────────────┼────────────┼────────┼────────┼──────────┼────────┼──────────┼─────────────┼────────────┤
│     1 │       1 │         17 │ 2019-11-05 09:01:00 │ 2019-12-08 │      2 │      2 │        2 │      0 │ ios      │ checked_out │     800000 │
│     2 │      12 │          2 │ 2019-11-09 10:40:00 │ 2019-12-01 │      2 │      2 │        0 │      1 │ ios      │ checked_out │    3000000 │
│     3 │       7 │          2 │ 2019-11-11 22:18:00 │ 2019-11-20 │      3 │      2 │        1 │      0 │ ios      │ checked_out │    4500000 │
│     4 │      12 │          7 │ 2019-11-13 20:18:00 │ 2019-12-13 │      1 │      2 │        0 │      0 │ ios      │ checked_out │    1300000 │
│     5 │       9 │          2 │ 2019-11-15 11:49:00 │ 2019-12-07 │      2 │      1 │        0 │      0 │ android  │ checked_out │    3000000 │
└───────┴─────────┴────────────┴─────────────────────┴────────────┴────────┴────────┴──────────┴────────┴──────────┴─────────────┴────────────┘
```

See the columns of one table and their types:

```sql
DESCRIBE app.bookings;
```

```
┌──────────────────────┐
│       bookings       │
│                      │
│ id         integer   │
│ user_id    integer   │
│ listing_id integer   │
│ created_at timestamp │
│ check_in   date      │
│ nights     integer   │
│ adults     integer   │
│ children   integer   │
│ babies     integer   │
│ platform   varchar   │
│ state      varchar   │
│ amount_vnd bigint    │
└──────────────────────┘
```

Run your exercise file inside the shell with `.read`:

```
.read exercises/stage0/first_table.sql
```

The file creates a table and prints nothing. Look at the result. This is the file before you change it:

```sql
FROM bookings_by_state LIMIT 3;
```

```
┌─────────────┐
│    state    │
│   varchar   │
├─────────────┤
│ checked_out │
│ checked_out │
│ checked_out │
└─────────────┘
```

It has one row per booking, not one row per state. You fix that in the next exercise.

Type `.quit` to leave. Each time you run `play.py`, it builds the file again, so you cannot damage anything.

## How a check runs

![On the left, play.py makes a database file that you type SQL into. On the right, pressing v uses a new database every time: load the app tables, build earlier tables, run your file, check your tables. The same .sql file goes into both.](../../images/stage0/meet_the_data/01_shell_and_check.png)

When you press `v`, the course:

1. Builds a new, empty database in memory and loads the app tables.
2. Runs the course's own version of the tables from earlier exercises, if this exercise needs any.
3. Runs your file.
4. Checks your tables.

So a mistake in Stage 2 cannot break Stage 5. Nothing you do in the shell can break a check. The check only reads your `.sql` file, so save the file before you press `v`.

## Two DuckDB shortcuts

`FROM t;` is short for `SELECT * FROM t;`.

`GROUP BY ALL` groups by every selected column that is not an aggregate. Here it groups by `rating`:

```sql
SELECT rating, count(*) AS reviews
FROM app.reviews
GROUP BY ALL
ORDER BY rating;
```

```
┌────────┬─────────┐
│ rating │ reviews │
│ int32  │  int64  │
├────────┼─────────┤
│      2 │      26 │
│      3 │      24 │
│      4 │      50 │
│      5 │      81 │
└────────┴─────────┘
```

The course uses both when you look around. Other databases may not have them.

## Three habits

- Start each table with `CREATE OR REPLACE TABLE name AS`. If the table exists, it is replaced, so you can run the file again.
- End each statement with `;`.
- Use the exact table and column names from the task. The check looks for those names.

## Worked example

In the shell, read booking 44 and count all bookings:

```sql
SELECT * FROM app.bookings WHERE id = 44;
```

```
┌───────┬─────────┬────────────┬─────────────────────┬────────────┬────────┬────────┬──────────┬────────┬──────────┬─────────────┬────────────┐
│  id   │ user_id │ listing_id │     created_at      │  check_in  │ nights │ adults │ children │ babies │ platform │    state    │ amount_vnd │
│ int32 │  int32  │   int32    │      timestamp      │    date    │ int32  │ int32  │  int32   │ int32  │ varchar  │   varchar   │   int64    │
├───────┼─────────┼────────────┼─────────────────────┼────────────┼────────┼────────┼──────────┼────────┼──────────┼─────────────┼────────────┤
│    44 │       5 │          2 │ 2020-01-04 10:30:00 │ 2020-01-14 │      1 │      2 │        0 │      0 │ web      │ checked_out │    1500000 │
└───────┴─────────┴────────────┴─────────────────────┴────────────┴────────┴────────┴──────────┴────────┴──────────┴─────────────┴────────────┘
```

```sql
SELECT count(*) FROM app.bookings;
```

```
┌──────────────┐
│ count_star() │
│    int64     │
├──────────────┤
│          400 │
└──────────────┘
```

There are 400 bookings. Keep that number in mind: a table with one row per booking must have 400 rows.

## Common mistakes

- **Forgetting the schema.** Write `app.bookings`, not `bookings`.
- **Running `play.py` inside the DuckDB shell.** It is a command for your terminal. Leave the shell with `.quit` first.
- **Forgetting the `;`.** The shell waits for more input until it sees one.
- **Expecting the shell to count as a check.** Only `v` in the course checks your work.

Press `n` to move on.
