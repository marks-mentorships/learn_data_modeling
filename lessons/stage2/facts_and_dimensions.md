# Facts and dimensions

A dimensional model sorts your data into two kinds of table. To do that, you give every column a role.

## A fact table records events

A **fact table** holds things that happened: one booking, or one payment. You say its grain as "one row per booking".

It has many rows. Its columns are mostly keys and numbers.

## A dimension table describes things

A **dimension** describes who, what, where or when: guests, listings, dates. One row per listing, for example.

It has fewer rows than a fact table. It holds the text you filter and group by. In larger models a dimension also has more columns than the fact. This course's star is small, so you will not see that difference yet.

## Three roles for a column

- A **measure** is a number about the event that you add up, such as `amount_vnd`.
- A **key** points at a row in another table, such as `listing_id`.
- An **attribute** describes something. You use it in `GROUP BY` or in `WHERE`, such as `room_type`.

## The question test

Take the question "What is the revenue **by** city **for** entire homes?"

- "Revenue" is the thing you sum. It is the measure.
- The words after "by" and "for" are attributes. "City" goes after `GROUP BY`. "Entire homes" goes in `WHERE`.

![The question "revenue by city for entire homes". An arrow leads from "revenue" to amount_vnd in the fact table fct_bookings. Arrows lead from "city" and "entire homes" to city_name and room_type in the dimension dim_listing.](../../images/stage2/facts_and_dimensions/01_question_to_columns.png)

In a star, the question becomes this query. `fct_bookings` and `dim_listing` are tables that you build in this stage.

```sql
SELECT l.city_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
  AND l.room_type = 'entire home'
GROUP BY l.city_name
ORDER BY revenue_vnd DESC;
```

```
┌──────────────────┬─────────────┐
│    city_name     │ revenue_vnd │
│     varchar      │   int128    │
├──────────────────┼─────────────┤
│ Hanoi            │   189700000 │
│ Hoi An           │   159300000 │
│ Da Nang          │   144550000 │
│ Da Lat           │    34400000 │
│ Ho Chi Minh City │    11250000 │
│ Singapore        │     5400000 │
└──────────────────┴─────────────┘
```

Revenue here counts finished stays only, so the query also filters on `state`.

## A number can be an attribute

`listings.nightly_price_vnd` is a number, but it describes the listing. It is not something that happened.

```sql
SELECT sum(nightly_price_vnd) AS total_of_prices
FROM app.listings;
```

```
┌─────────────────┐
│ total_of_prices │
│     int128      │
├─────────────────┤
│        28150000 │
└─────────────────┘
```

The query runs, but the result means nothing. Nobody earned or paid 28,150,000 dong. You filter or group by a price. You do not add prices up over listings.

## A key with no dimension

The booking id stays in the fact table. There is nothing more to say about a booking id, so it gets no dimension of its own. This is a **degenerate dimension**.

## Worked example: the columns of app.bookings

Here are two real rows:

```sql
SELECT id, user_id, listing_id, nights, adults, platform, state, amount_vnd
FROM app.bookings
WHERE id IN (43, 44)
ORDER BY id;
```

```
┌───────┬─────────┬────────────┬────────┬────────┬──────────┬─────────────┬────────────┐
│  id   │ user_id │ listing_id │ nights │ adults │ platform │    state    │ amount_vnd │
│ int32 │  int32  │   int32    │ int32  │ int32  │ varchar  │   varchar   │   int64    │
├───────┼─────────┼────────────┼────────┼────────┼──────────┼─────────────┼────────────┤
│    43 │      12 │          8 │      5 │      2 │ web      │ checked_out │    3000000 │
│    44 │       5 │          2 │      1 │      2 │ web      │ checked_out │    1500000 │
└───────┴─────────┴────────────┴────────┴────────┴──────────┴─────────────┴────────────┘
```

All 12 columns of the table, sorted into roles:

| Column | Role | Why |
|---|---|---|
| `id` | degenerate dimension | It identifies the booking and has no table of its own |
| `user_id` | key | Points at a guest |
| `listing_id` | key | Points at a listing |
| `created_at` | key | Its day points at a date. Stage 3 builds the date dimension |
| `check_in` | key | Also points at a date |
| `nights` | measure | You can total the nights |
| `adults` | measure | You can total the guests |
| `children` | measure | Same as `adults` |
| `babies` | measure | Same as `adults` |
| `amount_vnd` | measure | You can total the money |
| `platform` | attribute | You group by it. It stays on the fact table |
| `state` | attribute | You filter on it. It stays on the fact table |

Most attributes live in dimensions. `platform` and `state` describe the booking itself, and each is one short word, so they stay on the fact row.

## Common mistakes

- **Calling every number a measure.** A price list, a year or a postcode is a number that you do not add up.
- **Calling an id a measure.** The sum of `user_id` means nothing.
- **Building a dimension for the booking id.** It would hold one column that the fact already has.

Press `n` to move on.
