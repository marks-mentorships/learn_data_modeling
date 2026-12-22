# Join a fact to the right version

`dim_listing_history` has one row per listing and version. A booking belongs to one of those versions. This page shows how to find it, and which version to report.

## The lookup

Listing 8 changed twice. Here are its three versions:

```sql
SELECT listing_key, room_type, nightly_price_vnd, valid_from, valid_to
FROM dim_listing_history
WHERE listing_id = 8
ORDER BY valid_from;
```

```
┌─────────────┬──────────────┬───────────────────┬────────────┬────────────┐
│ listing_key │  room_type   │ nightly_price_vnd │ valid_from │  valid_to  │
│    int64    │   varchar    │       int64       │    date    │    date    │
├─────────────┼──────────────┼───────────────────┼────────────┼────────────┤
│          13 │ private room │            600000 │ 2019-10-26 │ 2020-02-01 │
│          14 │ entire home  │            700000 │ 2020-02-01 │ 2020-05-20 │
│          15 │ entire home  │            900000 │ 2020-05-20 │ 9999-12-31 │
└─────────────┴──────────────┴───────────────────┴────────────┴────────────┘
```

A **point-in-time join** matches on two things:

1. The natural key: the same listing.
2. The date: the version that was valid on that day.

The date test has two parts. The day is on or after `valid_from`, and before `valid_to`.

```sql
SELECT b.id AS booking_id, b.created_at::DATE AS booked_on,
       d.listing_key, d.valid_from, d.valid_to
FROM app.bookings b
JOIN dim_listing_history d
  ON  d.listing_id = b.listing_id
  AND b.created_at::DATE >= d.valid_from
  AND b.created_at::DATE <  d.valid_to
WHERE b.id IN (43, 87, 328)
ORDER BY b.id;
```

```
┌────────────┬────────────┬─────────────┬────────────┬────────────┐
│ booking_id │ booked_on  │ listing_key │ valid_from │  valid_to  │
│   int32    │    date    │    int64    │    date    │    date    │
├────────────┼────────────┼─────────────┼────────────┼────────────┤
│         43 │ 2020-01-04 │          13 │ 2019-10-26 │ 2020-02-01 │
│         87 │ 2020-02-01 │          14 │ 2020-02-01 │ 2020-05-20 │
│        328 │ 2020-05-22 │          15 │ 2020-05-20 │ 9999-12-31 │
└────────────┴────────────┴─────────────┴────────────┴────────────┘
```

Each booking found one version. `created_at` has a time of day, and `::DATE` keeps only the day.

![A timeline of listing 8 with three versions: private room at 600,000 from 2019-10-26, entire home at 700,000 from 2020-02-01, entire home at 900,000 from 2020-05-20. Booking 43 falls in the first, booking 87 sits exactly on 2020-02-01 and belongs to the second, booking 328 falls in the third.](../../images/stage6/as_of_joins/01_bookings_on_timeline.png)

## The change day

Booking 87 was made on 2020-02-01, the day listing 8 changed. The old version ends that day and the new one starts that day. `valid_to` is left out, so only the new version matches.

`BETWEEN` includes both ends. Look what it does:

```sql
SELECT b.id AS booking_id, d.listing_key, d.nightly_price_vnd
FROM app.bookings b
JOIN dim_listing_history d
  ON  d.listing_id = b.listing_id
  AND b.created_at::DATE BETWEEN d.valid_from AND d.valid_to
WHERE b.id = 87
ORDER BY d.listing_key;
```

```
┌────────────┬─────────────┬───────────────────┐
│ booking_id │ listing_key │ nightly_price_vnd │
│   int32    │    int64    │       int64       │
├────────────┼─────────────┼───────────────────┤
│         87 │          13 │            600000 │
│         87 │          14 │            700000 │
└────────────┴─────────────┴───────────────────┘
```

One booking became two rows. Its money is now counted twice.

## Store the key once

Do the point-in-time join while you load the fact, and keep `listing_key` in the fact. Reports then join on `listing_key` alone. They always get the right version, and nobody has to repeat the date test.

## Which date?

Use the date of the event that the fact records. `fct_bookings` records bookings, and the price was agreed on the booking day. So use `created_at`, not `check_in`.

## Prove it

The app computed `amount_vnd` with the price of that day. So `nights` times the price of the version you picked must equal `amount_vnd`. Booking 43 was made on 2020-01-04 for 5 nights:

| Price used | 5 nights | `amount_vnd` |
| --- | --- | --- |
| 600,000, the version on the booking day | 3,000,000 | 3,000,000 |
| 900,000, the price today | 4,500,000 | 3,000,000 |

## As it was, or as it is

There are two honest questions about the same money.

- Revenue by room type **as booked**: join the fact on `listing_key`.
- Revenue by **today's** room type: go from that version to the current row of the same listing, through `listing_id`.

```sql
SELECT f.booking_id,
       booked.room_type AS room_type_when_booked,
       cur.room_type    AS room_type_now,
       f.amount_vnd
FROM fct_bookings f
JOIN dim_listing_history AS booked ON booked.listing_key = f.listing_key
JOIN dim_listing_history AS cur
  ON cur.listing_id = booked.listing_id AND cur.is_current
WHERE f.booking_id IN (43, 87, 328)
ORDER BY f.booking_id;
```

```
┌────────────┬───────────────────────┬───────────────┬────────────┐
│ booking_id │ room_type_when_booked │ room_type_now │ amount_vnd │
│   int32    │        varchar        │    varchar    │   int64    │
├────────────┼───────────────────────┼───────────────┼────────────┤
│         43 │ private room          │ entire home   │    3000000 │
│         87 │ entire home           │ entire home   │    1400000 │
│        328 │ entire home           │ entire home   │    2700000 │
└────────────┴───────────────────────┴───────────────┴────────────┘
```

Booking 43 is private room money in the first report and entire home money in the second. The total is the same in both. Only the split changes.

`AND cur.is_current` matters. Without it, each booking matches every version of its listing.

## Say which one you used

A column called `room_type` does not tell the reader which of the two it is. Put it in the column name or the title: `room_type_when_booked`, `room_type_now`.

## Common mistakes

- **Joining on `listing_id` alone.** A booking of a listing with three versions appears three times.
- **Using `BETWEEN`.** A booking made on a change day matches two versions.
- **Always taking the current version.** Old bookings get today's price, and the amounts no longer agree.
- **Using `check_in` to pick the price.** The price was agreed on the booking day.
- **Forgetting `is_current` on the second copy.** Money is counted once per version.

Press `n` to move on.
