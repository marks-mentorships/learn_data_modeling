# Load new versions every day

A history table is only useful if it keeps up with the app. This page adds one day of changes with two statements, and you can run them twice without harm.

## Why not rebuild

Most sources overwrite. When a price changes, the app keeps the new price only. If all you get is today's export, the past exists nowhere but in your table. Drop it and rebuild, and the past is gone.

On 2020-07-01 a new export arrives: `app.listings_20200701`. The view `incoming` gives it the column names of `dim_listing_history`:

```sql
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd
FROM app.listings_20200701 l
JOIN app.cities c ON c.id = l.city_id;
```

Listing 3 has a new price in it: 1,250,000. Here is listing 3 before the load:

```sql
SELECT listing_key, room_type, nightly_price_vnd, valid_from, valid_to, is_current
FROM dim_listing_history
WHERE listing_id = 3
ORDER BY valid_from;
```

```
┌─────────────┬──────────────┬───────────────────┬────────────┬────────────┬────────────┐
│ listing_key │  room_type   │ nightly_price_vnd │ valid_from │  valid_to  │ is_current │
│    int64    │   varchar    │       int64       │    date    │    date    │  boolean   │
├─────────────┼──────────────┼───────────────────┼────────────┼────────────┼────────────┤
│           4 │ entire home  │           1100000 │ 2019-10-11 │ 2020-01-20 │ false      │
│           5 │ entire home  │           1250000 │ 2020-01-20 │ 2020-04-15 │ false      │
│           6 │ private room │           1150000 │ 2020-04-15 │ 9999-12-31 │ true       │
└─────────────┴──────────────┴───────────────────┴────────────┴────────────┴────────────┘
```

## Step 1: close

For each current row whose values differ from the export, set `valid_to` to the load day and `is_current` to false. `UPDATE ... FROM` updates a table with values from a second one.

```sql
UPDATE dim_listing_history AS h
SET valid_to = DATE '2020-07-01', is_current = false
FROM incoming i
WHERE i.listing_id = h.listing_id
  AND h.is_current
  AND (i.room_type IS DISTINCT FROM h.room_type
       OR i.nightly_price_vnd IS DISTINCT FROM h.nightly_price_vnd);

SELECT listing_key, nightly_price_vnd, valid_from, valid_to, is_current
FROM dim_listing_history
WHERE listing_id = 3
ORDER BY valid_from;
```

```
┌─────────────┬───────────────────┬────────────┬────────────┬────────────┐
│ listing_key │ nightly_price_vnd │ valid_from │  valid_to  │ is_current │
│    int64    │       int64       │    date    │    date    │  boolean   │
├─────────────┼───────────────────┼────────────┼────────────┼────────────┤
│           4 │           1100000 │ 2019-10-11 │ 2020-01-20 │ false      │
│           5 │           1250000 │ 2020-01-20 │ 2020-04-15 │ false      │
│           6 │           1150000 │ 2020-04-15 │ 2020-07-01 │ false      │
└─────────────┴───────────────────┴────────────┴────────────┴────────────┘
```

Key 6 now ends on 2020-07-01. For a moment listing 3 has no current row.

## Step 2: insert

Add a row for each listing in the export that has no current row. That one rule covers both cases: changed listings, which you closed a moment ago, and new listings.

`NOT EXISTS` is true when its subquery returns no rows.

```sql
INSERT INTO dim_listing_history
  (listing_key, listing_id, title, city_name, region, room_type,
   nightly_price_vnd, valid_from, valid_to, is_current)
SELECT (SELECT max(listing_key) FROM dim_listing_history)
         + row_number() OVER (ORDER BY i.listing_id),
       i.listing_id, i.title, i.city_name, i.region, i.room_type,
       i.nightly_price_vnd,
       DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i
WHERE NOT EXISTS (
  SELECT 1 FROM dim_listing_history h
  WHERE h.listing_id = i.listing_id AND h.is_current
);

SELECT listing_key, nightly_price_vnd, valid_from, valid_to, is_current
FROM dim_listing_history
WHERE listing_id = 3
ORDER BY valid_from;
```

```
┌─────────────┬───────────────────┬────────────┬────────────┬────────────┐
│ listing_key │ nightly_price_vnd │ valid_from │  valid_to  │ is_current │
│    int64    │       int64       │    date    │    date    │  boolean   │
├─────────────┼───────────────────┼────────────┼────────────┼────────────┤
│           4 │           1100000 │ 2019-10-11 │ 2020-01-20 │ false      │
│           5 │           1250000 │ 2020-01-20 │ 2020-04-15 │ false      │
│           6 │           1150000 │ 2020-04-15 │ 2020-07-01 │ false      │
│          41 │           1250000 │ 2020-07-01 │ 9999-12-31 │ true       │
└─────────────┴───────────────────┴────────────┴────────────┴────────────┘
```

![Listing 3 three times. Before: the row with key 6 at 1,150,000 is open until 9999-12-31. After step 1: key 6 ends on 2020-07-01. After step 2: key 6 stays closed and a new open row with key 41 at 1,250,000 starts on 2020-07-01. Running both steps again changes nothing.](../../images/stage6/loading_history/01_close_then_insert.png)

## Compare safely

`a <> b` gives NULL when either side is NULL, and `WHERE` drops a row whose test is NULL. So a value that changes from empty to filled goes unnoticed. `a IS DISTINCT FROM b` treats NULL as a value and always answers true or false.

```sql
SELECT NULL <> 900000 AS with_not_equal,
       NULL IS DISTINCT FROM 900000 AS with_is_distinct,
       NULL IS DISTINCT FROM NULL AS two_nulls;
```

```
┌────────────────┬──────────────────┬───────────┐
│ with_not_equal │ with_is_distinct │ two_nulls │
│    boolean     │     boolean      │  boolean  │
├────────────────┼──────────────────┼───────────┤
│ NULL           │ true             │ false     │
└────────────────┴──────────────────┴───────────┘
```

## New keys

`(SELECT max(listing_key) FROM dim_listing_history)` is the highest key so far. `row_number()` adds 1, 2, 3 on top of it. Never renumber old rows: facts point at them.

## Safe to run twice

Run both statements again. Then count the rows:

```sql
UPDATE dim_listing_history AS h
SET valid_to = DATE '2020-07-01', is_current = false
FROM incoming i
WHERE i.listing_id = h.listing_id
  AND h.is_current
  AND (i.room_type IS DISTINCT FROM h.room_type
       OR i.nightly_price_vnd IS DISTINCT FROM h.nightly_price_vnd);

INSERT INTO dim_listing_history
  (listing_key, listing_id, title, city_name, region, room_type,
   nightly_price_vnd, valid_from, valid_to, is_current)
SELECT (SELECT max(listing_key) FROM dim_listing_history)
         + row_number() OVER (ORDER BY i.listing_id),
       i.listing_id, i.title, i.city_name, i.region, i.room_type,
       i.nightly_price_vnd,
       DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i
WHERE NOT EXISTS (
  SELECT 1 FROM dim_listing_history h
  WHERE h.listing_id = i.listing_id AND h.is_current
);

SELECT count(*) AS n_rows, count(*) FILTER (WHERE is_current) AS n_current
FROM dim_listing_history;
```

```
┌────────┬───────────┐
│ n_rows │ n_current │
│ int64  │   int64   │
├────────┼───────────┤
│     44 │        25 │
└────────┴───────────┘
```

The table had 40 rows before the first load and 44 after it. The second run added nothing: no row differs, and every listing in the export has a current row. A step that gives the same result however many times you run it is called **idempotent**. A load that failed halfway can then be run again.

Listing 24 is not in the export. Neither statement touches it, so its last row stays current. `count(*) FILTER (WHERE ...)` counts only the rows that pass the test.

## Why not one MERGE

A changed listing needs two things: an update of the old row and a new row. In a `MERGE`, each matched pair of rows gets only the first `WHEN` clause that applies. Here is a small copy of listing 3:

```sql
CREATE TEMP TABLE history (listing_id INT, price BIGINT, is_current BOOLEAN);
INSERT INTO history VALUES (3, 1150000, true);

MERGE INTO history AS h
USING (SELECT 3 AS listing_id, 1250000 AS price) AS i
ON h.listing_id = i.listing_id AND h.is_current
WHEN MATCHED AND h.price <> i.price THEN UPDATE SET is_current = false
WHEN NOT MATCHED THEN INSERT VALUES (i.listing_id, i.price, true);

SELECT * FROM history;
```

```
┌────────────┬─────────┬────────────┐
│ listing_id │  price  │ is_current │
│   int32    │  int64  │  boolean   │
├────────────┼─────────┼────────────┤
│          3 │ 1150000 │ false      │
└────────────┴─────────┴────────────┘
```

The old row is closed, and no new row was added. The pair matched, so `WHEN NOT MATCHED` did not apply. Two statements are easier to read and to check.

## Check your history

After a load, three rules must hold for each listing:

- **No overlaps.** A version does not start before the one before it ends.
- **No gaps.** A version starts on the day the one before it ends.
- **One current row.** Exactly one row has `is_current`.

`lead` reads a value from the next row, so it puts the next start beside each end:

```sql
SELECT listing_key, valid_from, valid_to,
       lead(valid_from) OVER (ORDER BY valid_from) AS next_from,
       is_current
FROM dim_listing_history
WHERE listing_id = 3
ORDER BY valid_from;
```

```
┌─────────────┬────────────┬────────────┬────────────┬────────────┐
│ listing_key │ valid_from │  valid_to  │ next_from  │ is_current │
│    int64    │    date    │    date    │    date    │  boolean   │
├─────────────┼────────────┼────────────┼────────────┼────────────┤
│           4 │ 2019-10-11 │ 2020-01-20 │ 2020-01-20 │ false      │
│           5 │ 2020-01-20 │ 2020-04-15 │ 2020-04-15 │ false      │
│           6 │ 2020-04-15 │ 2020-07-01 │ 2020-07-01 │ false      │
│          41 │ 2020-07-01 │ 9999-12-31 │ NULL       │ true       │
└─────────────┴────────────┴────────────┴────────────┴────────────┘
```

Each `valid_to` equals the `next_from` beside it, and only the last row is current. Listing 3 is clean.

## Common mistakes

- **Inserting before closing.** The changed listing still has a current row, so the insert skips it. The update then closes it, and it is left with no current row.
- **Closing every current row.** Unchanged listings get a new version each day.
- **Comparing with `<>`.** A change to or from NULL is missed.
- **Renumbering the keys.** Facts then point at the wrong versions.
- **Forgetting new listings.** A load that only handles changes never adds them.

Press `n` to move on.
