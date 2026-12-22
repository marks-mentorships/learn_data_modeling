# Bridge tables

So far each booking points at exactly one row of each dimension. Some relationships are not like that.

## The problem

A listing has several amenities. An amenity belongs to many listings. This is a **many-to-many** relationship. One column in the listing dimension cannot hold it.

The same happens with hosts: some listings have two or three hosts who share the income.

## The bridge

A **bridge** is a table with one row per pair. `app.listing_amenities` has one row per listing and amenity, `listing_id, amenity_id`. It sits between the listing and the list of amenity names.

The fact holds `listing_key`, which points at one version of a listing. The bridge holds `listing_id`. So you join the fact to `dim_listing_history` first, and then use its `listing_id` to reach the bridge.

## It fans out, on purpose

Booking 118 is a stay at listing 14, which has four amenities.

```sql
SELECT f.booking_id, a.amenity_name, f.amount_vnd
FROM fct_bookings f
JOIN dim_listing_history h   ON h.listing_key = f.listing_key
JOIN app.listing_amenities x ON x.listing_id = h.listing_id
JOIN app.amenities a         ON a.id = x.amenity_id
WHERE f.booking_id = 118
ORDER BY a.amenity_name;
```

```
┌────────────┬──────────────────┬────────────┐
│ booking_id │   amenity_name   │ amount_vnd │
│   int32    │     varchar      │   int64    │
├────────────┼──────────────────┼────────────┤
│        118 │ air conditioning │   11700000 │
│        118 │ pool             │   11700000 │
│        118 │ washer           │   11700000 │
│        118 │ wifi             │   11700000 │
└────────────┴──────────────────┴────────────┘
```

Each line is right: this booking did earn 11,700,000 VND at a listing with a pool. But the lines do not add up to the total. A sum of these four rows says 46,800,000. When you report revenue by amenity, say so in the report.

## For yes/no questions, use EXISTS

"How many bookings were at a listing with a kitchen or parking?" The answer for each booking is yes or no. A join to the bridge gives one row per match:

```sql
SELECT count(*) AS n_rows, count(DISTINCT f.booking_id) AS bookings
FROM fct_bookings f
JOIN dim_listing_history h   ON h.listing_key = f.listing_key
JOIN app.listing_amenities x ON x.listing_id = h.listing_id
WHERE x.amenity_id IN (2, 4);  -- kitchen, parking
```

```
┌────────┬──────────┐
│ n_rows │ bookings │
│ int64  │  int64   │
├────────┼──────────┤
│    340 │      273 │
└────────┴──────────┘
```

`EXISTS` is true when its subquery finds at least one row. It adds no rows, so each booking is counted once:

```sql
SELECT count(*) AS bookings
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
WHERE EXISTS (
  SELECT 1
  FROM app.listing_amenities x
  WHERE x.listing_id = h.listing_id
    AND x.amenity_id IN (2, 4)
);
```

```
┌──────────┐
│ bookings │
│  int64   │
├──────────┤
│      273 │
└──────────┘
```

`count(DISTINCT ...)` rescues a count. It does not rescue a sum of money. `EXISTS` works for both.

## Weights

Sometimes the money must be shared. Then give each bridge row a **weight**: the part that belongs to that row. The weights of one listing must add up to 1. `sum(amount_vnd * weight)` then adds up to the total.

![Listing 14 on the left, connected to three hosts on the right. An example amount of 1,000,000 VND is split: Quang Bui weight 0.5 gets 500,000, Nga Ho 0.3 gets 300,000, Duc Mai 0.2 gets 200,000.](../../images/stage8/bridge_tables/01_shared_listing.png)

Here are the hosts of listing 14. `share_pct` is a percentage.

```sql
SELECT * FROM app.listing_hosts WHERE listing_id = 14 ORDER BY share_pct DESC;
```

```
┌────────────┬─────────┬───────────┐
│ listing_id │ host_id │ share_pct │
│   int32    │  int32  │   int32   │
├────────────┼─────────┼───────────┤
│         14 │       4 │        50 │
│         14 │       9 │        30 │
│         14 │      10 │        20 │
└────────────┴─────────┴───────────┘
```

And here is booking 118 split over them. You build a bridge like `bridge` in the last exercise of this stage.

```sql
CREATE TEMP TABLE bridge AS
SELECT listing_id, host_id, share_pct / 100 AS weight
FROM app.listing_hosts;

SELECT f.booking_id, o.host_name, x.weight, f.amount_vnd,
       f.amount_vnd * x.weight AS share_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
JOIN bridge x              ON x.listing_id = h.listing_id
JOIN app.hosts o           ON o.id = x.host_id
WHERE f.booking_id = 118
ORDER BY x.weight DESC;
```

```
┌────────────┬───────────┬────────┬────────────┬───────────┐
│ booking_id │ host_name │ weight │ amount_vnd │ share_vnd │
│   int32    │  varchar  │ double │   int64    │  double   │
├────────────┼───────────┼────────┼────────────┼───────────┤
│        118 │ Quang Bui │    0.5 │   11700000 │ 5850000.0 │
│        118 │ Nga Ho    │    0.3 │   11700000 │ 3510000.0 │
│        118 │ Duc Mai   │    0.2 │   11700000 │ 2340000.0 │
└────────────┴───────────┴────────┴────────────┴───────────┘
```

5,850,000 + 3,510,000 + 2,340,000 = 11,700,000. Nothing is counted twice and nothing is lost.

## Which one?

| The question | Weight? |
|---|---|
| "Money that involved X", such as revenue of listings with a pool | No |
| "Money that belongs to X", such as the income of one host | Yes |

## Common mistakes

- **Adding up the lines of a report by amenity.** The sum is bigger than the real total.
- **Joining to the bridge for a yes/no question.** A listing with both amenities is counted twice.
- **An inner join to a bridge with gaps.** Listing 18 has no amenities. Its 9 checked-out bookings, 49,000,000 VND, drop out of an inner join to the amenity bridge.
- **Adding a weight column and not using it.** Each host still gets the full amount.
- **Splitting equally when the shares differ.** Use the agreed shares.

Press `n` to move on.
