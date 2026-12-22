# When a dimension changes

## Things change

Listing 8, Train Street Flat, started as a private room. On 2020-02-01 it became an entire home.

```sql
SELECT changed_on, room_type, nightly_price_vnd
FROM app.listing_changes
WHERE listing_id = 8
ORDER BY changed_on;
```

```
┌────────────┬──────────────┬───────────────────┐
│ changed_on │  room_type   │ nightly_price_vnd │
│    date    │   varchar    │       int64       │
├────────────┼──────────────┼───────────────────┤
│ 2019-10-26 │ private room │            600000 │
│ 2020-02-01 │ entire home  │            700000 │
│ 2020-05-20 │ entire home  │            900000 │
└────────────┴──────────────┴───────────────────┘
```

A **slowly changing dimension** (SCD) is a dimension with values that change now and then. You must decide what the table remembers. There are two common answers.

![Listing 8 on 2020-02-01. Type 1 keeps one row: private room is crossed out and entire home is written over it. Type 2 keeps two rows: private room from 2019-10-26 to 2020-02-01, and entire home from 2020-02-01 to 9999-12-31.](../../images/stage5/scd_types/01_type1_vs_type2.png)

## Type 1: overwrite

**Type 1** writes the new value over the old one. The dimension has one row per listing and shows only today.

Old bookings are then reported under the new value. Booking 43 was made on 2020-01-04, when listing 8 was a private room: 5 nights at 600,000. Today's listing table says something else:

```sql
SELECT b.id, b.created_at::DATE AS booked_on, l.room_type, b.nights, b.amount_vnd
FROM app.bookings b
JOIN app.listings l ON l.id = b.listing_id
WHERE b.id = 43;
```

```
┌───────┬────────────┬─────────────┬────────┬────────────┐
│  id   │ booked_on  │  room_type  │ nights │ amount_vnd │
│ int32 │    date    │   varchar   │ int32  │   int64    │
├───────┼────────────┼─────────────┼────────┼────────────┤
│    43 │ 2020-01-04 │ entire home │      5 │    3000000 │
└───────┴────────────┴─────────────┴────────┴────────────┘
```

A report of revenue by room type now counts this booking as "entire home". Type 1 is right for a correction, such as a typo in a title. The old value was never true, so nobody needs it.

## Type 2: add a row

**Type 2** keeps the old row, closes it with an end date, and adds a new row. The dimension has one row per listing and version. A **version** is one of those rows.

Old bookings keep the value they were made with. Type 2 is right when the change is real and reports need the past.

The drawing shows listing 8 as it stood on 2020-02-01. The change on 2020-05-20 adds a third row later.

## Decide per column

One dimension can overwrite one column and keep history for another. Ask the person who uses the report: "Should last year's numbers change when this value changes?"

- Yes: type 1.
- No: type 2.

Two other types exist. **Type 0** never changes the value. **Type 3** keeps one previous value in an extra column.

## Type 1 in SQL

A small example. `dim_room` has one row per room. `new_rooms` is today's export.

```sql
CREATE TABLE dim_room (room_id INTEGER, title VARCHAR, price_vnd BIGINT);
INSERT INTO dim_room VALUES (1, 'Blue Room', 500000), (2, 'Red Room', 800000);

CREATE TABLE new_rooms (room_id INTEGER, title VARCHAR, price_vnd BIGINT);
INSERT INTO new_rooms VALUES (1, 'Blue Room', 550000), (3, 'Green Room', 400000);
```

Room 1 has a new price. Room 3 is new. Room 2 is not in the export.

Change the rows that exist with `UPDATE ... FROM`. Then add the new ones with `INSERT`.

```sql
UPDATE dim_room
SET price_vnd = new_rooms.price_vnd
FROM new_rooms
WHERE new_rooms.room_id = dim_room.room_id;

INSERT INTO dim_room
SELECT * FROM new_rooms
WHERE room_id NOT IN (SELECT room_id FROM dim_room);

SELECT * FROM dim_room ORDER BY room_id;
```

```
┌─────────┬────────────┬───────────┐
│ room_id │   title    │ price_vnd │
│  int32  │  varchar   │   int64   │
├─────────┼────────────┼───────────┤
│       1 │ Blue Room  │    550000 │
│       2 │ Red Room   │    800000 │
│       3 │ Green Room │    400000 │
└─────────┴────────────┴───────────┘
```

Room 2 is still there. Run the two statements again and the table stays the same.

`MERGE INTO` does both steps in one statement. Run it instead of the two statements above:

```sql
MERGE INTO dim_room
USING new_rooms ON new_rooms.room_id = dim_room.room_id
WHEN MATCHED THEN UPDATE SET price_vnd = new_rooms.price_vnd
WHEN NOT MATCHED THEN INSERT;
```

It gives the same three rows. The bare `INSERT` here takes every column of `new_rooms`, so both tables need the same columns in the same order.

## Common mistakes

- **Rebuilding the dimension from the export.** A row that left the export is lost, and old bookings still point at it.
- **Inserting every row of the export.** Rows that exist are then there twice.
- **Using type 1 for a real change.** Last year's report gives different numbers today.

Press `n` to move on.
