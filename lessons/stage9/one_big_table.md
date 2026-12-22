# When one big table is fine

A star keeps facts and dimensions apart. The reader joins them in every query. Some readers cannot or will not write joins.

## What it is

**One big table** is a fact table with its dimension columns already joined. It is often called **OBT**. The reader writes no joins.

`obt_bookings` has one row per booking.

![On the left, the star: fct_bookings joined to dim_guest, dim_listing_history and dim_date. An arrow leads to the wide table obt_bookings, showing booking 44. Below it, two listings with no bookings are not in the table.](../../images/stage9/one_big_table/01_star_to_wide.png)

## A worked example

This is booking 44 as one row of `obt_bookings`. The last column shows where each value comes from.

| column | value | from |
|---|---|---|
| `booking_id` | 44 | `fct_bookings` |
| `booked_on` | 2020-01-04 | `dim_date`, joined on the booking date |
| `booked_month_name` | January | `dim_date`, joined on the booking date |
| `check_in_on` | 2020-01-14 | `dim_date`, joined on the check-in date |
| `guest_country` | Singapore | `dim_guest` |
| `city_name` | Hanoi | `dim_listing_history` |
| `region` | North | `dim_listing_history` |
| `room_type` | entire home | `dim_listing_history` |
| `platform` | web | `fct_bookings` |
| `state` | checked_out | `fct_bookings` |
| `nights` | 1 | `fct_bookings` |
| `amount_vnd` | 1500000 | `fct_bookings` |

The city, region and room type come from the listing version that was booked.

## Why it works today

DuckDB and Snowflake are **column stores**. They keep each column apart. A query reads only the columns it uses. They also compress repeated text well. So writing `Singapore` on many rows costs little.

## When it is fine

- It holds one fact.
- One team reads it, for one dashboard or a spreadsheet export.
- It is rebuilt from the star each time.

## When it hurts

**Things with no facts vanish.** `obt_bookings` has one row per booking. A listing that nobody booked has no row. No query on this table can find it.

**Two facts do not fit one grain.** A booking can have several payments. Here payments are joined onto the big table:

```sql
SELECT count(*) AS row_count,
       sum(o.amount_vnd) AS amount_vnd,
       sum(p.amount_vnd) AS received_vnd
FROM obt_bookings o
LEFT JOIN app.payments p ON p.booking_id = o.booking_id;
```

```
┌───────────┬────────────┬──────────────┐
│ row_count │ amount_vnd │ received_vnd │
│   int64   │   int128   │    int128    │
├───────────┼────────────┼──────────────┤
│       596 │ 1947850000 │   1104665000 │
└───────────┴────────────┴──────────────┘
```

There are 400 bookings worth 1,306,100,000. The join made 596 rows and a total of 1,947,850,000. That is fan-out.

**A correction must be copied into the table.** Say guest 5 gave the wrong country. In the star you fix one row of `dim_guest` (type 1). A stored big table repeats the country on every booking of that guest:

```sql
SELECT count(*) AS rows_to_fix
FROM obt_bookings o
JOIN fct_bookings f ON f.booking_id = o.booking_id
JOIN dim_guest g ON g.guest_key = f.guest_key
WHERE g.guest_id = 5;
```

```
┌─────────────┐
│ rows_to_fix │
│    int64    │
├─────────────┤
│           6 │
└─────────────┘
```

You must update those rows or rebuild the table. Until then it shows the old country.

**Definitions get copied.** Three big tables may each define revenue. Change the rule once and two of them are wrong.

## Build it on top of the star

The star holds the logic once. The big table is a view of it for readers. Make it with `CREATE VIEW`, or rebuild a stored table each time the star changes. Never fix values in the big table by hand.

## Name columns for readers

A reader cannot see which table a column came from. Two columns called `country_name` would be a guess. Use `guest_country` and `city_name`.

## Common mistakes

- **Building the big table straight from the app tables.** The logic then lives outside the star, and every new table repeats it.
- **Adding a second fact to it.** Rows are copied and totals grow.
- **Counting listings or guests from it.** Those with no bookings are missing.
- **Keeping names like `country_name`.** Readers cannot tell whose country it is.

Press `n` to move on.
