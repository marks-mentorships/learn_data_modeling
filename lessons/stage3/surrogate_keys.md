# Surrogate keys and the unknown member

So far your dimensions use the ids from the app. Now a dimension gets its own key, and every fact gets a row to point at.

## Two kinds of key

A **natural key** comes from the source. `users.id` is one.

A **surrogate key** is a number your model makes up, such as `guest_key`. It has no meaning. It only points at one row of one dimension.

## Why make your own

- Two source systems can use the same id for two different people.
- Later you will keep several rows for one listing, one row per version. Then `listing_id` is no longer unique.
- You need a key that means "we do not know". The app has no id for that.

## How to make one

`row_number()` numbers the rows 1, 2, 3 in the order you choose. `UNION ALL` puts one more row under the result. Here is a small dimension of cities:

```sql
-- one row per city, plus the unknown city
CREATE TEMP TABLE dim_city AS
SELECT row_number() OVER (ORDER BY city_name) AS city_key,
       id AS city_id,
       city_name
FROM app.cities
UNION ALL
SELECT -1, NULL, 'Unknown';

SELECT * FROM dim_city ORDER BY city_key;
```

```
┌──────────┬─────────┬──────────────────┐
│ city_key │ city_id │    city_name     │
│  int64   │  int32  │     varchar      │
├──────────┼─────────┼──────────────────┤
│       -1 │    NULL │ Unknown          │
│        1 │       5 │ Da Lat           │
│        2 │       2 │ Da Nang          │
│        3 │       1 │ Hanoi            │
│        4 │       4 │ Ho Chi Minh City │
│        5 │       3 │ Hoi An           │
│        6 │       6 │ Singapore        │
└──────────┴─────────┴──────────────────┘
```

Notice that `city_key` and `city_id` are different numbers for most cities. If you mix them up, facts point at the wrong city, and a check can catch it. Da Nang and Singapore have the same number in both columns, by luck: for them a mix-up stays hidden.

The course numbers guests in the order of `email`. No guest gets a key equal to the id, so a mix-up always shows.

`TEMP` means that the table is gone when you close the shell.

## The unknown member

The extra row with key `-1` and the text `Unknown` is the **unknown member**. A fact with no match gets `-1`, never NULL.

In this app, 9 bookings have no `user_id`. Another 15 point at a user who was deleted (ids 81 to 83).

![Three bookings. Booking 44 with user 5 points at the guest row for Jia Koh. Booking 35 with an empty user_id and booking 19 with deleted user 81 both point at the row with guest_key -1, Unknown.](../../images/stage3/surrogate_keys/01_unknown_member.png)

## Why not NULL

An inner join drops a row when the key is NULL, or when it matches nothing. So the total of a report changes with the join. Here is the total through an inner join on the app's ids:

```sql
SELECT count(*) AS n, sum(b.amount_vnd) AS total
FROM app.bookings b
JOIN app.users u ON u.id = b.user_id;
```

```
┌───────┬────────────┐
│   n   │   total    │
│ int64 │   int128   │
├───────┼────────────┤
│   376 │ 1224550000 │
└───────┴────────────┘
```

The same kind of query on a fact with `guest_key`, joined to a `dim_guest` that has the unknown member:

```sql
SELECT count(*) AS n, sum(f.amount_vnd) AS total
FROM fct_bookings f
JOIN dim_guest g USING (guest_key);
```

```
┌───────┬────────────┐
│   n   │   total    │
│ int64 │   int128   │
├───────┼────────────┤
│   400 │ 1306100000 │
└───────┴────────────┘
```

All 400 bookings are there. The inner join on app ids lost 24 bookings and 81,550,000 VND. You build these two tables in the next two exercises.

## Look the key up when you load the fact

The app's booking holds `user_id`, not `guest_key`. So the load looks the key up:

1. `LEFT JOIN` the dimension on the natural key. Every booking stays.
2. Where nothing matched, the key is NULL. Write `coalesce(g.guest_key, -1)`.

`coalesce` returns its first argument that is not NULL.

## Rebuilds

`row_number()` can hand out different numbers when you rebuild a dimension after rows are added. A fact built earlier then points at the wrong rows. So rebuild the facts in the same run. Real pipelines keep the old keys, or make the key from a hash of the natural key.

## Common mistakes

- **Putting the app id in the key column.** `user_id AS guest_key` points at whichever guest happens to have that number.
- **Using an inner join to look up the key.** Bookings with no guest vanish from the fact.
- **Leaving the key NULL.** The next inner join drops the row.
- **Forgetting the `-1` row.** Then `-1` in the fact points at nothing.

Press `n` to move on.
