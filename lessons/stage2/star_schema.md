# The star schema

A **star schema** is one fact table joined directly to its dimensions. Drawn on paper, the fact sits in the middle and each dimension is one join away.

![On the left, the app chain bookings, listings, cities, countries takes three joins. On the right, fct_bookings joins once to dim_listing, which holds Lake View Studio with city_name Hanoi, region North and country_name Vietnam on the same row.](../../images/stage2/star_schema/01_chain_to_star.png)

## Flatten the dimension

In the app, a listing's country is two tables away: `listings` points at `cities`, and `cities` points at `countries`.

A dimension copies the city, the region and the country onto the listing row. This is called **flattening**.

A dimension that keeps the chain as separate tables is called a **snowflake** schema. The name means the shape, not the Snowflake product. A snowflake repeats less text, but questions about city or country need more joins.

## Repeating text is fine here

22 of the 24 listings will say "Vietnam" on their row. That is fine. Nobody edits these tables by hand. When a name changes in the app, a rebuild sets every copy.

## Worked example: one row of dim_listing

Listing 2 comes from three source rows:

```sql
SELECT id, title, city_id, room_type, nightly_price_vnd
FROM app.listings
WHERE id = 2;

SELECT * FROM app.cities WHERE id = 1;

SELECT * FROM app.countries WHERE country_code = 'VN';
```

```
┌───────┬──────────────────┬─────────┬─────────────┬───────────────────┐
│  id   │      title       │ city_id │  room_type  │ nightly_price_vnd │
│ int32 │     varchar      │  int32  │   varchar   │       int64       │
├───────┼──────────────────┼─────────┼─────────────┼───────────────────┤
│     2 │ Lake View Studio │       1 │ entire home │           1400000 │
└───────┴──────────────────┴─────────┴─────────────┴───────────────────┘
┌───────┬───────────┬─────────┬──────────────┐
│  id   │ city_name │ region  │ country_code │
│ int32 │  varchar  │ varchar │   varchar    │
├───────┼───────────┼─────────┼──────────────┤
│     1 │ Hanoi     │ North   │ VN           │
└───────┴───────────┴─────────┴──────────────┘
┌──────────────┬──────────────┐
│ country_code │ country_name │
│   varchar    │   varchar    │
├──────────────┼──────────────┤
│ VN           │ Vietnam      │
└──────────────┴──────────────┘
```

In `dim_listing` they become one row:

| listing_id | title | room_type | nightly_price_vnd | city_name | region | country_name |
|---|---|---|---|---|---|---|
| 2 | Lake View Studio | entire home | 1400000 | Hanoi | North | Vietnam |

`nightly_price_vnd` is the price of the listing today. A booking keeps its own amount in `amount_vnd`. Booking 44 cost 1,500,000 for one night in this listing, because the listing's price was different then. Stage 5 deals with changes.

## A dimension lists every member

`dim_listing` has one row for every listing, also for a listing with no bookings. A guest dimension has one row for every account, also for people who never booked.

If a dimension held only members with facts, it could not answer "who never booked?".

## The query shape

Most questions on a star have this shape:

```sql
SELECT attributes, sum(measure)
FROM fact
JOIN dimension USING (key)
GROUP BY attributes;
```

`USING (key)` joins on a column that has the same name in both tables. For example, bookings and booked amount per country, in every state:

```sql
SELECT l.country_name,
       count(*)          AS bookings,
       sum(f.amount_vnd) AS total_vnd
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
GROUP BY l.country_name
ORDER BY l.country_name;
```

```
┌──────────────┬──────────┬────────────┐
│ country_name │ bookings │ total_vnd  │
│   varchar    │  int64   │   int128   │
├──────────────┼──────────┼────────────┤
│ Singapore    │       32 │   34200000 │
│ Vietnam      │      368 │ 1271900000 │
└──────────────┴──────────┴────────────┘
```

## Check the fact after a join

A dimension has one row per key. So joining it to the fact must not change the number of fact rows or the total. Check it:

```sql
SELECT count(*) AS bookings, sum(f.amount_vnd) AS total_vnd
FROM fct_bookings f
JOIN dim_listing l USING (listing_id);
```

```
┌──────────┬────────────┐
│ bookings │ total_vnd  │
│  int64   │   int128   │
├──────────┼────────────┤
│      400 │ 1306100000 │
└──────────┴────────────┘
```

`fct_bookings` alone also has 400 rows and 1,306,100,000. More rows would mean the dimension repeats a key. Fewer rows would mean that some keys have no match.

Fewer rows happens with guests. Some bookings have no `user_id`, and some belong to deleted accounts. An inner join to users loses them:

```sql
SELECT count(*) AS bookings, sum(b.amount_vnd) AS total_vnd
FROM app.bookings b
JOIN app.users u ON u.id = b.user_id;
```

```
┌──────────┬────────────┐
│ bookings │ total_vnd  │
│  int64   │   int128   │
├──────────┼────────────┤
│      376 │ 1224550000 │
└──────────┴────────────┘
```

24 bookings are gone: 9 with no user and 15 from deleted accounts. Stage 3 gives them an "Unknown" guest, so that no join drops them.

## Facts keep rows as they are

Do not filter on `state` when you build the fact table. A cancelled booking happened too. Each report decides which states to count.

## Names

- A fact table starts with `fct_` and a dimension starts with `dim_`.
- Name columns for the reader: `guest_id`, not `id`. A column called `id` in five tables means five different things.

## Common mistakes

- **Building a fact with an inner join to a dimension's source.** Rows without a match disappear, and no error tells you.
- **Building a dimension from the fact.** Members with no facts go missing.
- **Keeping the city and country in separate tables.** Every person then writes the chain of joins again.
- **Filtering cancelled bookings out of the fact.** Nobody can count cancellations after that.

Press `n` to move on.
