# Type 2: rows with a lifetime

## New columns

A type 2 dimension has one row per listing and version. Each row says when it was true:

- `valid_from`: the day this version started.
- `valid_to`: the day the next version started.
- `is_current`: true for the latest version.
- A **surrogate key** per version, here `listing_key`. `listing_id` now repeats, so it cannot tell two rows apart.

Here are the three versions of listing 8. You build this table in the next exercise.

```sql
SELECT listing_key, listing_id, room_type, nightly_price_vnd, valid_from, valid_to, is_current
FROM dim_listing_history
WHERE listing_id = 8
ORDER BY valid_from;
```

```
┌─────────────┬────────────┬──────────────┬───────────────────┬────────────┬────────────┬────────────┐
│ listing_key │ listing_id │  room_type   │ nightly_price_vnd │ valid_from │  valid_to  │ is_current │
│    int64    │   int32    │   varchar    │       int64       │    date    │    date    │  boolean   │
├─────────────┼────────────┼──────────────┼───────────────────┼────────────┼────────────┼────────────┤
│          13 │          8 │ private room │            600000 │ 2019-10-26 │ 2020-02-01 │ false      │
│          14 │          8 │ entire home  │            700000 │ 2020-02-01 │ 2020-05-20 │ false      │
│          15 │          8 │ entire home  │            900000 │ 2020-05-20 │ 9999-12-31 │ true       │
└─────────────┴────────────┴──────────────┴───────────────────┴────────────┴────────────┴────────────┘
```

![A timeline for listing 8 with three bars: 600,000 private room from 2019-10-26, 700,000 entire home from 2020-02-01, and 900,000 entire home from 2020-05-20 with an arrow to 9999-12-31. Each bar has a filled dot at its start. The first two bars have an open dot at their end, and the last one ends in an arrow.](../../images/stage5/scd_type2/01_listing_8_timeline.png)

## Half-open ranges

A version is valid from `valid_from` up to, but not including, `valid_to`. This is a **half-open range**. The next version starts on exactly that day, so there is no gap and no overlap.

The test for one day `d` is:

```sql
d >= valid_from AND d < valid_to
```

`BETWEEN` includes both ends. On the day of a change it finds two versions. Which version of listing 8 was valid on 2020-02-01?

```sql
SELECT listing_key, nightly_price_vnd, valid_from, valid_to
FROM dim_listing_history
WHERE listing_id = 8
  AND DATE '2020-02-01' BETWEEN valid_from AND valid_to
ORDER BY valid_from;
```

```
┌─────────────┬───────────────────┬────────────┬────────────┐
│ listing_key │ nightly_price_vnd │ valid_from │  valid_to  │
│    int64    │       int64       │    date    │    date    │
├─────────────┼───────────────────┼────────────┼────────────┤
│          13 │            600000 │ 2019-10-26 │ 2020-02-01 │
│          14 │            700000 │ 2020-02-01 │ 2020-05-20 │
└─────────────┴───────────────────┴────────────┴────────────┘
```

Two rows. A join like this counts a booking twice. The half-open test finds one:

```sql
SELECT listing_key, nightly_price_vnd, valid_from, valid_to
FROM dim_listing_history
WHERE listing_id = 8
  AND DATE '2020-02-01' >= valid_from
  AND DATE '2020-02-01' < valid_to;
```

```
┌─────────────┬───────────────────┬────────────┬────────────┐
│ listing_key │ nightly_price_vnd │ valid_from │  valid_to  │
│    int64    │       int64       │    date    │    date    │
├─────────────┼───────────────────┼────────────┼────────────┤
│          14 │            700000 │ 2020-02-01 │ 2020-05-20 │
└─────────────┴───────────────────┴────────────┴────────────┘
```

## The open end

The current version has no end yet. Teams write that in one of two ways: NULL, or a day far away such as `9999-12-31`.

This course uses `9999-12-31` in its own tables, because a comparison with NULL is never true:

```sql
SELECT DATE '2020-02-01' < NULL AS with_null,
       DATE '2020-02-01' < coalesce(NULL, DATE '9999-12-31') AS with_coalesce;
```

```
┌───────────┬───────────────┐
│ with_null │ with_coalesce │
│  boolean  │    boolean    │
├───────────┼───────────────┤
│ NULL      │ true          │
└───────────┴───────────────┘
```

`WHERE` keeps a row only when the test is true. NULL is not true, so the row is dropped.

## When you meet NULL

Another team's table may use NULL. Replace it before you compare:

```sql
d >= valid_from AND d < coalesce(valid_to, DATE '9999-12-31')
```

## Build it from a change log

`app.listing_changes` is a **change log**: one row each time a listing got a new room type or price. It has a start day but no end day.

The end of a version is the start of the next one. The window function `lead` reads a value from the next row. `PARTITION BY listing_id` keeps it inside one listing. Its third argument is the value to use when there is no next row.

```sql
SELECT changed_on,
       lead(changed_on) OVER w AS without_default,
       lead(changed_on, 1, DATE '9999-12-31') OVER w AS with_default
FROM app.listing_changes
WHERE listing_id = 8
WINDOW w AS (PARTITION BY listing_id ORDER BY changed_on)
ORDER BY changed_on;
```

```
┌────────────┬─────────────────┬──────────────┐
│ changed_on │ without_default │ with_default │
│    date    │      date       │     date     │
├────────────┼─────────────────┼──────────────┤
│ 2019-10-26 │ 2020-02-01      │ 2020-02-01   │
│ 2020-02-01 │ 2020-05-20      │ 2020-05-20   │
│ 2020-05-20 │ NULL            │ 9999-12-31   │
└────────────┴─────────────────┴──────────────┘
```

## Common mistakes

- **`BETWEEN` on a history table.** It returns two versions on the day of a change.
- **Ending a version one day early.** `next start - 1` is wrong with a half-open test: that day then has no version.
- **Forgetting NULL.** `d < valid_to` silently drops every current version when `valid_to` is NULL.
- **Joining on `listing_id` alone.** Every version matches, so rows repeat.

Press `n` to move on.
