# What one row means

Before you use a table, ask one question: what does one row stand for?

## Definition

The **grain** of a table is what one row stands for. Always say it as "one row per ...".

- `app.bookings`: one row per booking.
- `app.listing_hosts`: one row per listing and host.
- `app.listing_changes`: one row per listing and change date.

![Three tables with one row circled in each. In bookings the circled row is one booking. In listing_hosts it is one listing plus one host. In listing_changes it is one change to one listing.](../../images/stage1/grain/01_one_row_means.png)

## Grain and key

The columns that make a row unique are the grain written as columns. That set of columns is the **key**.

Sometimes it is one column. `app.countries` has one row per country, and `country_code` is its key.

Sometimes it takes several. `app.listing_amenities` has one row per listing and amenity, so its key is `listing_id, amenity_id`.

Many app tables also have an `id` column. It is unique, but it does not tell you what a row is.

## Test a claimed grain

Group by the columns you claim are the key. Keep the groups with more than one row. If no rows come back, the claim holds in this data.

`app.listing_hosts` says which hosts look after which listing:

```sql
SELECT * FROM app.listing_hosts
ORDER BY listing_id, host_id
LIMIT 5;
```

```
┌────────────┬─────────┬───────────┐
│ listing_id │ host_id │ share_pct │
│   int32    │  int32  │   int32   │
├────────────┼─────────┼───────────┤
│          1 │       1 │       100 │
│          2 │       2 │       100 │
│          3 │       3 │       100 │
│          4 │       2 │        60 │
│          4 │       5 │        40 │
└────────────┴─────────┴───────────┘
```

First claim: one row per listing. `HAVING` filters the groups after `GROUP BY`.

```sql
SELECT listing_id, count(*) AS row_count
FROM app.listing_hosts
GROUP BY listing_id
HAVING count(*) > 1
ORDER BY listing_id;
```

```
┌────────────┬───────────┐
│ listing_id │ row_count │
│   int32    │   int64   │
├────────────┼───────────┤
│          4 │         2 │
│          9 │         2 │
│         14 │         3 │
│         17 │         2 │
│         20 │         2 │
└────────────┴───────────┘
```

Rows came back, so the claim is false. Listing 4 has two hosts.

Second claim: one row per listing and host.

```sql
SELECT listing_id, host_id, count(*) AS row_count
FROM app.listing_hosts
GROUP BY listing_id, host_id
HAVING count(*) > 1;
```

```
┌────────────┬─────────┬───────────┐
│ listing_id │ host_id │ row_count │
│   int32    │  int32  │   int64   │
└────────────┴─────────┴───────────┘
               0 rows
```

No rows, so the claim holds.

You can also compare two counts. `count(DISTINCT (a, b))` counts the different pairs. It needs the inner brackets.

```sql
SELECT count(*) AS total_rows,
       count(DISTINCT listing_id) AS listings,
       count(DISTINCT (listing_id, host_id)) AS pairs
FROM app.listing_hosts;
```

```
┌────────────┬──────────┬───────┐
│ total_rows │ listings │ pairs │
│   int64    │  int64   │ int64 │
├────────────┼──────────┼───────┤
│         30 │       24 │    30 │
└────────────┴──────────┴───────┘
```

30 rows and 30 pairs: the pair is unique. 30 rows and 24 listings: `listing_id` alone repeats.

## Data can agree by luck

A query shows what is true today. It does not show what must be true. The meaning of the row decides the grain.

`full_name` in `app.users` could look like a key in a small sample. In the full table, 80 users share 46 names:

```sql
SELECT full_name, count(*) AS row_count
FROM app.users
GROUP BY full_name
HAVING count(*) > 1
ORDER BY row_count DESC, full_name
LIMIT 3;
```

```
┌─────────────┬───────────┐
│  full_name  │ row_count │
│   varchar   │   int64   │
├─────────────┼───────────┤
│ Khoa Nguyen │         5 │
│ Jia Koh     │         4 │
│ Phuc Nguyen │         4 │
└─────────────┴───────────┘
```

Even a column with no repeats today can repeat tomorrow. Two people can always have the same name.

## Why grain comes first

Every sum and every join later depends on the grain. If you think a table has one row per listing and it has one row per listing and host, a join on `listing_id` copies rows. Then your totals are too high, and no error tells you.

## Common mistakes

- **Answering with `id`.** It is unique, but it does not say what a row is.
- **Stopping at the first column.** `listing_id` repeats in `listing_hosts`. The key is two columns.
- **Using more columns than needed.** `listing_id, host_id, share_pct` is also unique, but `share_pct` adds nothing.
- **Trusting a sample.** Five rows with no repeats prove nothing about the other rows.

Press `n` to move on.
