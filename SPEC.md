# SPEC: Learn dimensional modeling (`modeling-learn`)

This is the design record of the course. Builders write the lessons, pages, hints, quizzes and drawings from it.

Every scaffold, solution and wrong answer below was run on DuckDB 2.0.1 with the verifier in the appendix: each scaffold fails, each solution passes, each wrong answer fails. The numbers come from the committed `data/*.csv`. If you change the data, a scaffold or a rule, run the tests again and correct the numbers.

## Contents

- Scope and shape of the course
- Tools and pinned versions
- Dataset
- How an exercise is checked
- Rules for builders
- Stages 0 to 9: every item in curriculum order
- Appendix: tested code for `verifier/model.py`, `play.py`, `extract_spec.py`, `tests/test_solutions.py`

## Scope and shape

Kimball-style modeling in plain SQL on DuckDB, for students and early-career analysts and engineers. Learners already know `SELECT`, `JOIN`, `GROUP BY`, CTEs and window functions (`row_number`, `lead`). The course explains modeling, and gives a short reminder where it uses `lead`, `FILTER` or `unnest`.

10 stages, 56 items: 20 lessons and 36 exercises. All exercises are `.sql` files and are checked offline.

| Stage | Items | Lessons | Exercises |
| --- | --- | --- | --- |
| 0 Setup | 4 | 2 | 2 |
| 1 Grain | 6 | 2 | 4 |
| 2 Star schema | 7 | 2 | 5 |
| 3 Keys and dates | 6 | 2 | 4 |
| 4 Fan-out and double counting | 5 | 2 | 3 |
| 5 Changing dimensions | 5 | 2 | 3 |
| 6 Using and loading history | 6 | 2 | 4 |
| 7 Three kinds of fact table | 5 | 2 | 3 |
| 8 Conformed dimensions and bridges | 6 | 2 | 4 |
| 9 One big table and a final build | 6 | 2 | 4 |

## Tools and pinned versions

Installed and imported in clean environments on 2026-12-22 (macOS arm64) with uv 0.13.6. The two DuckDB packages were checked on Python 3.11, 3.12, 3.13 and 3.15.

| Package | Pin | Why |
| --- | --- | --- |
| `duckdb` | `==2.0.1` | Runs the checks |
| `duckdb-cli` | `==2.0.1` | Puts a `duckdb` shell in the venv, for `play.py` |
| `pyyaml` | `>=6.0` | Reads `curriculum.yaml` |
| `pytest` | `>=8.0` (tested with 9.2.0) | Tests |
| `markdown` | `>=3.0` | `build_lessons.py` |
| `learn-engine` | git tag `v0.1.2` | CLI, quiz, `BaseVerifier` |

`requires-python = ">=3.11"`. `duckdb` 2.0.1 needs 3.11, and so does `contextlib.chdir` in the verifier. Keep both DuckDB pins equal: the database file that `play.py` writes is opened by the shell.

**Requires.** Python 3.11 or newer, `uv`, `git`, and a browser for the lesson pages. No Docker, no ports, no account, no network after the install. The `requires:` block of `curriculum.yaml` says this, and `modeling-learn doctor` checks it.

**DuckDB 2.0.1 behaviour that the content depends on** (each one was run):

- `7 / 2` is `3.5`; `7 // 2` is `3`. `10 / 0` is `inf`, not an error.
- `DATE + 1` is a DATE. `DATE + INTERVAL 1 DAY` is a TIMESTAMP. `date_trunc` on a TIMESTAMP returns a TIMESTAMP.
- `range(a, b, INTERVAL 1 DAY)` leaves out `b`. `generate_series` includes it. Both return TIMESTAMP values.
- `isodow` is 1 (Monday) to 7 (Sunday). `dayofweek` is 0 (Sunday) to 6 (Saturday).
- `sum` of an integer column is a HUGEINT.
- Selecting a column that is neither grouped nor aggregated is a Binder Error.
- In Python, use `con.execute(sql).fetchall()`. `fetchone()` on a relation from `duckdb.sql()` raises an error in 2.0.1.
- Only one process can open a database file for writing. That is why checks run in memory.
- A machine may have another `duckdb` on its PATH. `play.py` starts the one in the venv. Do not tell learners to run a bare `duckdb`.
- The shell switches to a different output format when it runs under an AI agent. To capture output for a lesson, run the venv's shell with `-no-agent`, or the tables will not look like the learner's.

## Dataset

A homestay booking app, the same company as in the learn-data comics. `data/generate.py` (standard library, seed `20200104`) writes the CSV files. The output was byte-identical on Python 3.11, 3.12 and 3.15. **The committed CSV files are the source of truth.** `data/load.sql` creates the schema `app` with exact types and loads them. "Today" is 2020-06-30; `app.listings_20200701` is the next day's export.

Money is in Vietnamese dong, whole numbers. No solution uses `current_date`, `now()`, `random()` or `hash()`.

| Table | Rows | One row is | Columns |
| --- | --- | --- | --- |
| `countries` | 5 | a country | `country_code`, `country_name` |
| `cities` | 6 | a city | `id`, `city_name`, `region`, `country_code` |
| `hosts` | 10 | a host | `id`, `host_name`, `joined_on` |
| `users` | 80 | an account | `id`, `full_name`, `email`, `country_code`, `signed_up_at` |
| `listings` | 24 | a listing, as it is today | `id`, `title`, `city_id`, `room_type`, `nightly_price_vnd`, `created_on` |
| `listings_20200701` | 24 | a listing, one day later | same as `listings` |
| `listing_changes` | 40 | a version of a listing | `id`, `listing_id`, `changed_on`, `room_type`, `nightly_price_vnd` |
| `listing_hosts` | 30 | a listing and one of its hosts | `listing_id`, `host_id`, `share_pct` |
| `amenities` | 6 | an amenity | `id`, `amenity_name` |
| `listing_amenities` | 79 | a listing and one amenity | `listing_id`, `amenity_id` |
| `bookings` | 400 | a booking | `id`, `user_id`, `listing_id`, `created_at`, `check_in`, `nights`, `adults`, `children`, `babies`, `platform`, `state`, `amount_vnd` |
| `payments` | 563 | a payment or a refund | `id`, `booking_id`, `paid_at`, `amount_vnd`, `kind` |
| `booking_events` | 1428 | an event in a booking's life | `id`, `booking_id`, `event`, `happened_at` |
| `reviews` | 181 | a review of a finished stay | `id`, `booking_id`, `rating`, `created_at` |
| `tickets` | 70 | a support ticket | `id`, `user_id`, `listing_id`, `opened_at`, `topic` |

Bookings by state: 310 `checked_out`, 50 `cancelled`, 27 `confirmed`, 7 `pending`, 6 `checked_in`. They run from 2019-11-05 to 2020-06-29.

**Cases planted on purpose.** Do not remove them; each one makes a typical mistake fail.

| Case | Catches |
| --- | --- |
| Rows 43 (user 12, listing 8) and 44 (user 5, listing 2) on 2020-01-04 | Continuity with the comic and the deck |
| 9 bookings with no `user_id`, 15 with a deleted user (ids 81 to 83) | Inner joins to guests, NULL keys |
| 16 bookings made on the exact day their listing changed | `BETWEEN` in point-in-time joins |
| `amount_vnd = nights * price of the version on the booking day`, always | A wrong version |
| 12 listings with 2 to 4 versions | Joining on `listing_id` alone |
| 0, 1 or 2 payment rows per booking | Fan-out and lost rows |
| 46 different names for 80 users, two listings called Cozy Studio | Grouping by a name |
| Listings 23 and 24 have no bookings | Reports built from facts only |
| Listing 21 has no bookings after its last change | Testing only the current version |
| Singapore has a ticket in June 2020 and no bookings | A left join where a full join is needed |
| "confirmed" saved twice for 9 bookings | Pivoting events without `min` |
| Stays that are open, confirmed or cancelled | NULL milestones |
| Host shares that sum to 100 per listing, not always equal | Missing or equal weights |
| Listing 18 has no amenities | Inner join to a bridge |
| Every listing with a pool has wifi, so never ask for "wifi or pool" | A filter on one amenity gives the same answer |
| Ticket 20 has no user and ticket 50 a deleted one (81) | An inner join from tickets to guests |
| Export of 2020-07-01: listings 3, 9 and 15 changed, 25 is new, 24 is gone, 20 did not change | Type 1 and type 2 loads, and rebuilding from the export |

## How an exercise is checked

One verifier class: **`ModelVerifier`**, registered under the name `model`, in `verifier/model.py`. The rules are in `model_checks` on each item in `curriculum.yaml`.

For every check it builds two new DuckDB databases in memory. Both get `data/load.sql` and the solutions of the items named in `setup`. One then runs the learner's file, the other runs the item's own solution from `solutions/`. The rules run in order.

| Rule | Passes when |
| --- | --- |
| (always first) run the file | The file has at least one statement and all of them run. On failure the check stops and shows DuckDB's message |
| `columns` | The table exists and has these columns. Extra columns are allowed. On failure the check stops, because later rules would only repeat "column not found" |
| `unique` | The table is not empty, and these columns together are never NULL and never repeat. This is the grain check |
| `relationship` | Every value of `column` is not NULL and is in `to.to_column`. This is the referential integrity check |
| `no_rows` | The query returns nothing |
| `matches` | The query returns the same rows for the learner and for the solution, in any order. `hide: true` counts wrong rows and does not show them |
| `rerun` | The learner's file runs a second time. The rules after it check the tables again |

Values are compared by meaning: all numbers as floats rounded to 4 places, a TIMESTAMP at midnight equals its DATE.

`unique` and `relationship` can pass on a table that lost rows, so they always come with a `matches` or `no_rows` rule. Surrogate key values are never the only proof: the rules join through the dimension and compare the app's own ids. `dim_guest_keyed` and `scd2_build` fix the key order in the task, so there the values are compared too. `scd2_load` compares the keys of the old versions.

Because `setup` runs the course's own solutions, skipping an exercise or getting it wrong never breaks a later one.

`play.py <id>` builds `playground/<id>.duckdb` with the same starting tables and opens the DuckDB shell on it. The verifier never opens that file, so an open shell cannot block a check.

## Rules for builders

- Start with these two commands, from the repo root, in an environment that has `pyyaml`. The first writes the four appendix files. The second writes `exercises/`, `originals/`, `solutions/`, `hints/` and `tests/wrong/`. Do not retype any of them.

  ```bash
  python -c "import re,pathlib as p;[(p.Path(f).parent.mkdir(exist_ok=True),p.Path(f).write_text(c)) for f,c in re.findall(r'^\x60{3}python (\S+)\n(.*?)^\x60{3}\$',p.Path('SPEC.md').read_text(),re.S|re.M)]"
  python extract_spec.py
  ```

- After a correction in this file, run `python extract_spec.py <id>` for that exercise only. The script never overwrites a hint file that exists, so correct that one by hand.
- Format the SQL in Hint 3 as a code block when you edit the hint files.
- `pyproject.toml` needs: both DuckDB pins; `modeling-learn` under `[project.scripts]` (the target depends on the engine); `verifier*` in the packages to find; and `pythonpath = ["."]` with `testpaths = ["tests"]` under `[tool.pytest.ini_options]`.
- `play.py`, `extract_spec.py`, `data/`, `solutions/` and `curriculum.yaml` are read from the course folder, so the course must be installed with `uv pip install -e .`, not built into a wheel.
- The scaffold is the exercise page. Its comments are the task as the learner reads it. There is no separate exercise HTML page.
- Item headings below are `### `id` (type) title`. In each exercise: **Goal**, scaffold, solution, wrong answers, **Verifier**, **Hints**.
- Lessons: write `lessons/stageN/<id>.md` from the outline, draw the one diagram, and take every number in the worked example from the data by running the query.
- Quizzes: `quiz/stageN.yaml`, one question per topic listed at the end of the stage, 8 to 12 questions in total. Where a stage lists 7 topics, ask two questions about one of them.
- `verifier/model.py` imports `BaseVerifier`, `TestResult` and `VerifyResult` from `learn_engine`. It needs nothing else from the engine.

## Stage 0 — Setup

### `what_is_modeling` (lesson) What is dimensional modeling?

**Goal.** Say what a dimensional model is for: tables arranged so that business questions are short to write and hard to get wrong.

**Outline.**
1. *The app database is built for the app.* One booking is one small insert. The facts about it are spread over `bookings`, `listings`, `cities` and `countries`, so nothing is stored twice.
2. *A question needs the opposite.* "Revenue per city" reads all bookings and joins three tables (four with the country name), every time, for every person who asks.
3. *A dimensional model.* Copy the data into two kinds of table: **facts** (what happened, with numbers) and **dimensions** (who, what, where, when). Name Ralph Kimball as the author of the method. One sentence each; Stage 2 does the detail.
4. *What you will build.* The final star: `fct_bookings` in the middle, `dim_guest`, `dim_listing_history`, `dim_date` around it.
5. *Where modeling sits.* App database, then ingestion, then these tables, then dashboards.

**Diagram.** Left, five small app tables with join lines. Right, the same data as one fact table with three dimensions around it. An arrow between them labelled "copy and rearrange".

**Worked example.** Booking 44: user 5 books listing 2 on 2020-01-04. Show the row in `app.bookings`, then the four lookups needed to say "a guest from X booked a home in Hanoi". Read the real values from `data/`.

### `meet_the_data` (lesson) The app tables and how checks work

**Goal.** Know the 15 source tables, how to open them in a DuckDB shell, and what happens when you press `v`.

**Outline.**
1. *The company.* A homestay booking app. The copy was taken at the end of 2020-06-30. That is "today" in every exercise.
2. *The tables.* The table list from the Dataset section of this file, with what one row means. All live in the schema `app`; your own tables have no prefix.
3. *Open them.* `python play.py first_table` builds `playground/first_table.duckdb` and starts the DuckDB shell. Show `.tables`, `SELECT * FROM app.bookings LIMIT 5;`, `DESCRIBE app.bookings;`, `.read exercises/stage0/first_table.sql`, `.quit`.
4. *How a check runs.* `v` builds a new empty database in memory, loads the app tables, runs the course's own version of tables from earlier exercises, runs your file, then checks your tables. So a mistake in Stage 2 cannot break Stage 5, and nothing you do in the shell can break a check.
5. *Two DuckDB shortcuts.* `FROM t;` is short for `SELECT * FROM t;`. `GROUP BY ALL` groups by every selected column that is not an aggregate. The course uses both when you look around; other databases may not have them.
6. *Three habits.* Start each table with `CREATE OR REPLACE TABLE name AS`. End each statement with `;`. Use the exact table and column names from the task.

**Diagram.** Two boxes. "play.py: a file you can look around in" with a person typing SQL, and "press v: a new database every time" with four steps: app tables, earlier tables, your file, checks. Your `.sql` file points into both.

**Worked example.** Open the shell and read booking 44. Then `SELECT count(*) FROM app.bookings;` gives 400.

### `first_table` (exercise) Build your first table

**Goal.** Create a table from a query and pass a check.

```sql scaffold
-- Exercise: build your first table
--
-- Goal: count the bookings in each state.
--
-- Task:
--   Create the table bookings_by_state with one row per state and the columns
--     state      the booking state
--     bookings   how many bookings are in that state
--   Read from app.bookings.
--
-- Try it: python play.py first_table
--         .read exercises/stage0/first_table.sql
--         FROM bookings_by_state;
-- Check it: press v. Expect 5 rows.

CREATE OR REPLACE TABLE bookings_by_state AS
SELECT state
FROM app.bookings;
-- TODO: add the count, and group the rows
```

```sql solution
CREATE OR REPLACE TABLE bookings_by_state AS
SELECT state,
       count(*) AS bookings
FROM app.bookings
GROUP BY state;
```

```sql wrong counts distinct listings instead of bookings
CREATE OR REPLACE TABLE bookings_by_state AS
SELECT state, count(DISTINCT listing_id) AS bookings FROM app.bookings GROUP BY state;
```

**Verifier.** `columns`, `unique` on `state`, then `matches` on all rows. The scaffold fails because it has no `bookings` column and repeats each state once per booking (400 rows).

**Hints.**
1. You want one row per state. Which clause turns many rows into one row per value?
2. Add `count(*) AS bookings` to the SELECT list, and `GROUP BY state` after `FROM`.
3. The query is `SELECT state, count(*) AS bookings FROM app.bookings GROUP BY state;` under the `CREATE OR REPLACE TABLE` line that is already there.

### `app_question` (exercise) Answer a question from the app tables

**Goal.** Feel the cost of the app's layout: one simple question, four tables.

```sql scaffold
-- Exercise: answer a question from the app tables
--
-- Goal: revenue per city, straight from the app's own tables. You will answer
-- the same kind of question again in Stage 2, from a star schema.
--
-- Task:
--   Create the table city_revenue with one row per city and the columns
--     city_name
--     country_name
--     revenue_vnd    total amount_vnd of the bookings with state 'checked_out'
--
--   The path: app.bookings.listing_id -> app.listings.id
--             app.listings.city_id    -> app.cities.id
--             app.cities.country_code -> app.countries.country_code
--
-- Check it: press v. Expect 6 rows that add up to 993,750,000.

CREATE OR REPLACE TABLE city_revenue AS
SELECT l.city_id,
       sum(b.amount_vnd) AS revenue_vnd
FROM app.bookings b
JOIN app.listings l ON l.id = b.listing_id
GROUP BY l.city_id;
-- TODO: join the city and the country, and keep only checked_out bookings
```

```sql solution
CREATE OR REPLACE TABLE city_revenue AS
SELECT c.city_name,
       co.country_name,
       sum(b.amount_vnd) AS revenue_vnd
FROM app.bookings b
JOIN app.listings l   ON l.id = b.listing_id
JOIN app.cities c     ON c.id = l.city_id
JOIN app.countries co ON co.country_code = c.country_code
WHERE b.state = 'checked_out'
GROUP BY c.city_name, co.country_name;
```

```sql wrong forgets the state filter
CREATE OR REPLACE TABLE city_revenue AS
SELECT c.city_name, co.country_name, sum(b.amount_vnd) AS revenue_vnd
FROM app.bookings b JOIN app.listings l ON l.id = b.listing_id
JOIN app.cities c ON c.id = l.city_id JOIN app.countries co USING (country_code)
GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `city_name`, `matches` on all rows. The scaffold fails because `city_name` and `country_name` are missing.

**Hints.**
1. `app.listings` already gives you a `city_id`. Two more joins turn it into a city name and then a country name.
2. Join `app.cities c ON c.id = l.city_id` and `app.countries co ON co.country_code = c.country_code`. The filter goes in `WHERE`, before the grouping.
3. Select `c.city_name, co.country_name, sum(b.amount_vnd) AS revenue_vnd`, add `WHERE b.state = 'checked_out'`, and `GROUP BY c.city_name, co.country_name`.

### Quiz topics (Stage 0)

1. What an app database is built to do well (small writes, one record at a time).
2. What a dimensional model is built to do well (reading many rows for a question).
3. Fact or dimension, in one-line examples.
4. Which schema holds the source tables, and where your own tables go.
5. What `CREATE OR REPLACE TABLE ... AS` does when the table exists.
6. What pressing `v` runs, and why an earlier mistake does not carry over.
7. Which date counts as today in the dataset.

## Stage 1 — Grain

### `grain` (lesson) What one row means

**Goal.** Define grain as the meaning of one row, and test a claimed grain with SQL.

**Outline.**
1. *Definition.* The **grain** of a table is what one row stands for. Say it as "one row per ...".
2. *Grain and key.* The columns that make a row unique are the grain written as columns. One column (`users`: `email`) or several (`listing_hosts`: `listing_id, host_id`). Do not name the keys of the other tables in `find_the_grain`.
3. *Test it.* `GROUP BY` the claimed key, `HAVING count(*) > 1`. No rows back means the claim holds in this data. Or compare `count(*)` with `count(DISTINCT (a, b))`.
4. *Data can agree by luck.* Uniqueness today is evidence. The meaning decides. `full_name` looks like a key until two people share a name.
5. *Why it comes first.* Every sum and join later depends on it.

**Diagram.** Three small tables side by side with one row highlighted in each and a label under it: "one booking", "one listing + one host", "one change to one listing".

**Worked example.** `app.listing_hosts`: `listing_id` repeats (30 rows, 24 listings), `(listing_id, host_id)` does not. Show both queries and their output.

### `find_the_grain` (exercise) Find the grain of five tables

**Goal.** Name the columns that identify one row.

```sql scaffold
-- Exercise: find the grain of five tables
--
-- Goal: name the columns that identify one row in each table.
--
-- Task:
--   Replace each '?' with the column, or the columns separated by a comma,
--   that identify one row by meaning. Do not answer with the column id: it is
--   unique, but it does not tell you what a row is.
--   Use as few columns as you can. If a code and a name would both work,
--   answer with the code.
--
-- Tip: open the tables with  python play.py find_the_grain  and test an idea:
--   SELECT listing_id, count(*) FROM app.listing_hosts GROUP BY ALL HAVING count(*) > 1;
--
-- Check it: press v.

CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES
  ('countries',         '?'),
  ('listing_hosts',     '?'),
  ('listing_amenities', '?'),
  ('listing_changes',   '?'),
  ('reviews',           '?')
) AS t (table_name, key_columns);
```

```sql solution
CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES
  ('countries',         'country_code'),
  ('listing_hosts',     'listing_id, host_id'),
  ('listing_amenities', 'listing_id, amenity_id'),
  ('listing_changes',   'listing_id, changed_on'),
  ('reviews',           'booking_id')
) AS t (table_name, key_columns);
```

```sql wrong stops at the first column
CREATE OR REPLACE TABLE grain_answers AS
SELECT * FROM (VALUES ('countries','country_code'),('listing_hosts','listing_id'),('listing_amenities','listing_id'),
  ('listing_changes','listing_id'),('reviews','booking_id')) AS t (table_name, key_columns);
```

**Verifier.** `unique` on `table_name`, then one `matches` rule per table (with `hide`), so the learner sees which table is wrong but not the answer. The query lowercases the text, removes spaces and sorts the column names, so `host_id, listing_id` is accepted. The scaffold fails all five.

**Hints.**
1. Read a few rows of each table and finish the sentence "one row per ...". The words after "per" are your columns.
2. Two of the tables connect two things, so each needs two columns. One table records changes over time, so it needs the thing and the date. A booking gets at most one review.
3. `country_code`; `listing_id, host_id`; `listing_id, amenity_id`; `listing_id, changed_on`; `booking_id`.

### `prove_the_grain` (exercise) Test three claims about grain

**Goal.** Check a claimed grain with counts instead of trusting it.

```sql scaffold
-- Exercise: test three claims about grain
--
-- A teammate says:
--   users           has one row per full_name
--   reviews         has one row per booking_id
--   booking_events  has one row per booking_id and event
--
-- Task:
--   Create the table grain_checks with one row per claim and the columns
--     table_name     'users', 'reviews' or 'booking_events'
--     total_rows     count(*)
--     distinct_keys  how many different values the claimed key has
--     claim_holds    true when the two counts are equal
--   The first claim is done. Add the other two with UNION ALL.
--
-- Tip: count(DISTINCT (a, b)) counts different pairs. Mind the inner brackets.
--
-- Check it: press v. Expect 3 rows. One claim holds.

CREATE OR REPLACE TABLE grain_checks AS
SELECT 'users' AS table_name,
       count(*) AS total_rows,
       count(DISTINCT full_name) AS distinct_keys,
       count(*) = count(DISTINCT full_name) AS claim_holds
FROM app.users;
-- TODO: replace the ; above, and add reviews and booking_events
```

```sql solution
CREATE OR REPLACE TABLE grain_checks AS
SELECT 'users' AS table_name,
       count(*) AS total_rows,
       count(DISTINCT full_name) AS distinct_keys,
       count(*) = count(DISTINCT full_name) AS claim_holds
FROM app.users
UNION ALL
SELECT 'reviews', count(*), count(DISTINCT booking_id),
       count(*) = count(DISTINCT booking_id)
FROM app.reviews
UNION ALL
SELECT 'booking_events', count(*), count(DISTINCT (booking_id, event)),
       count(*) = count(DISTINCT (booking_id, event))
FROM app.booking_events;
```

```sql wrong tests only half of the last key
CREATE OR REPLACE TABLE grain_checks AS
SELECT 'users' AS table_name, count(*) AS total_rows, count(DISTINCT full_name) AS distinct_keys, count(*) = count(DISTINCT full_name) AS claim_holds FROM app.users
UNION ALL SELECT 'reviews', count(*), count(DISTINCT booking_id), count(*) = count(DISTINCT booking_id) FROM app.reviews
UNION ALL SELECT 'booking_events', count(*), count(DISTINCT booking_id), count(*) = count(DISTINCT booking_id) FROM app.booking_events;
```

**Verifier.** `columns`, `unique` on `table_name`, `matches` on all rows. The scaffold fails because two rows are missing. The `booking_events` claim is false because the app saved "confirmed" twice for 9 bookings; Stage 7 has to deal with that.

**Hints.**
1. Copy the first SELECT twice and change the table and the key. `UNION ALL` puts the three results under each other.
2. The key of the third claim has two columns, so count pairs: `count(DISTINCT (booking_id, event))`. Only the last statement ends with `;`.
3. Add `UNION ALL SELECT 'reviews', count(*), count(DISTINCT booking_id), count(*) = count(DISTINCT booking_id) FROM app.reviews`, then the same for `app.booking_events` with the pair.

### `choosing_grain` (lesson) Choosing and changing a grain

**Goal.** Pick the grain of a new table on purpose, and know the two ways to change a grain.

**Outline.**
1. *Declare it before you write SQL.* Put it in a comment on the first line of the file: `-- one row per booking`.
2. *Go coarser.* `GROUP BY`. Payments become one row per booking. You lose detail: you can no longer ask about one payment.
3. *Go finer.* Split a row. A 3-night booking becomes 3 rows, one per night. Numbers must be **allocated**: 3,000,000 for 5 nights becomes 600,000 on each, so the total stays the same.
4. *Pick the finest grain that the business process records.* You can always sum up later. You cannot split a sum.
5. *Keep the rows with nothing.* A booking with no payment still needs a row with 0. Start `FROM` the table that defines the grain and `LEFT JOIN` the rest.
6. *One grain per table.* Never mix booking rows with monthly totals.

**Diagram.** Booking 43 (5 nights, 3,000,000) in the middle. An arrow up to a "per listing" total and an arrow down to five night rows of 600,000 each, with "still 3,000,000" beside them.

**Worked example.** Booking 43 split with `unnest(range(nights))`: 5 rows, nights 2020-01-13 to 2020-01-17, 600,000 each.

### `payments_per_booking` (exercise) Payments: one row per booking

**Goal.** Move to a coarser grain without losing bookings that have no payment.

```sql scaffold
-- Exercise: payments, one row per booking
--
-- Goal: app.payments has one row per payment. Build a table with one row per
-- booking, for ALL 400 bookings, also the ones nobody has paid for yet.
--
-- Task:
--   Create the table booking_payments with the columns
--     booking_id
--     payments       how many payment rows the booking has (0 when none)
--     received_vnd   the sum of its payments (0 when none). Refunds are
--                    negative rows, so a plain sum is right.
--
-- Check it: press v. Expect 400 rows that add up to 1,104,665,000.

CREATE OR REPLACE TABLE booking_payments AS
SELECT booking_id,
       count(*)        AS payments,
       sum(amount_vnd) AS received_vnd
FROM app.payments
GROUP BY booking_id;
-- TODO: bookings without a payment are missing
```

```sql solution
-- one row per booking
CREATE OR REPLACE TABLE booking_payments AS
SELECT b.id                           AS booking_id,
       count(p.id)                    AS payments,
       coalesce(sum(p.amount_vnd), 0) AS received_vnd
FROM app.bookings b
LEFT JOIN app.payments p ON p.booking_id = b.id
GROUP BY b.id;
```

```sql wrong count(*) gives 1 for a booking with no payment
CREATE OR REPLACE TABLE booking_payments AS
SELECT b.id AS booking_id, count(*) AS payments, coalesce(sum(p.amount_vnd), 0) AS received_vnd
FROM app.bookings b LEFT JOIN app.payments p ON p.booking_id = b.id GROUP BY b.id;
```

```sql wrong leaves NULL for a booking with no payment
CREATE OR REPLACE TABLE booking_payments AS
SELECT b.id AS booking_id, count(p.id) AS payments, sum(p.amount_vnd) AS received_vnd
FROM app.bookings b LEFT JOIN app.payments p ON p.booking_id = b.id GROUP BY b.id;
```

**Verifier.** `columns`, `unique` on `booking_id`, a `no_rows` rule for bookings that are missing, `matches` on all rows. The scaffold runs, but it has 367 rows, not 400.

**Hints.**
1. The table that defines the grain goes first in `FROM`. You want every booking, so start from `app.bookings`.
2. `LEFT JOIN app.payments` keeps bookings with no match, with NULL in the payment columns. `count(p.id)` skips those NULLs. `count(*)` does not.
3. `SELECT b.id AS booking_id, count(p.id) AS payments, coalesce(sum(p.amount_vnd), 0) AS received_vnd FROM app.bookings b LEFT JOIN app.payments p ON p.booking_id = b.id GROUP BY b.id;`

### `booking_nights` (exercise) Bookings: one row per night

**Goal.** Move to a finer grain and allocate the amount, so that totals stay correct.

```sql scaffold
-- Exercise: bookings, one row per night
--
-- Goal: "how full was each listing in March?" needs one row per night, not one
-- row per booking.
--
-- Task:
--   Create the table booking_nights with one row per booking and night, for
--   bookings that are not cancelled, and the columns
--     booking_id
--     listing_id
--     night        the date of the night. The first night is check_in.
--                  A booking of 3 nights has 3 rows.
--     amount_vnd   the part of the booking's amount that belongs to this night
--                  (split it equally)
--
-- Tip: unnest(range(3)) in the SELECT list makes three rows: 0, 1, 2.
--      DATE '2020-01-13' + 1 is DATE '2020-01-14'. unnest gives a BIGINT, so
--      cast it first: check_in + n::INTEGER.
--
-- Check it: press v. Expect 969 rows that add up to 1,128,850,000.

CREATE OR REPLACE TABLE booking_nights AS
SELECT id         AS booking_id,
       listing_id,
       check_in   AS night,
       amount_vnd
FROM app.bookings
WHERE state <> 'cancelled';
-- TODO: this is still one row per booking
```

```sql solution
-- one row per booking and night
CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (
  SELECT id, listing_id, check_in, nights, amount_vnd,
         unnest(range(nights)) AS n
  FROM app.bookings
  WHERE state <> 'cancelled'
)
SELECT id                    AS booking_id,
       listing_id,
       check_in + n::INTEGER AS night,
       amount_vnd / nights   AS amount_vnd
FROM numbered;
```

```sql wrong repeats the full amount on every night
CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (SELECT *, unnest(range(nights)) AS n FROM app.bookings WHERE state <> 'cancelled')
SELECT id AS booking_id, listing_id, check_in + n::INTEGER AS night, amount_vnd FROM numbered;
```

```sql wrong counts the check-out day as a night
CREATE OR REPLACE TABLE booking_nights AS
WITH numbered AS (SELECT *, unnest(generate_series(0, nights)) AS n FROM app.bookings WHERE state <> 'cancelled')
SELECT id AS booking_id, listing_id, check_in + n::INTEGER AS night, amount_vnd / nights AS amount_vnd FROM numbered;
```

**Verifier.** `columns`; `unique` on `booking_id, night`; `unique` on `listing_id, night` (a listing cannot be booked twice for one night, which is true in this data); `matches` on the summed amount per booking; `matches` on all rows. The scaffold fails: one row per booking, so the later nights are missing.

**Hints.**
1. You need a number for each night: 0, 1, 2 and so on, up to `nights - 1`. `range(nights)` makes that list and `unnest` turns the list into rows.
2. Do it in two steps. First a CTE with `unnest(range(nights)) AS n`. Then select `check_in + n::INTEGER` as the night and divide the amount by `nights`.
3. `WITH numbered AS (SELECT id, listing_id, check_in, nights, amount_vnd, unnest(range(nights)) AS n FROM app.bookings WHERE state <> 'cancelled') SELECT id AS booking_id, listing_id, check_in + n::INTEGER AS night, amount_vnd / nights AS amount_vnd FROM numbered;`

### Quiz topics (Stage 1)

1. The definition of grain, picked from similar statements.
2. The grain of `listing_hosts`, from sample rows.
3. The query that finds rows breaking a claimed grain.
4. Why a column that is unique today may still not be the key.
5. Coarser or finer: what each does to the row count.
6. Allocation: the amount on each row when a booking is split into nights.
7. `count(*)` against `count(p.id)` after a LEFT JOIN.
8. Why the finest recorded grain is the safe choice.

## Stage 2 — Star schema

### `facts_and_dimensions` (lesson) Facts and dimensions

**Goal.** Tell a measure from a key and from a descriptive attribute.

**Outline.**
1. *A fact table records events.* One booking, one payment. Many rows: keys and numbers.
2. *A dimension table describes things.* Guests, listings, dates. Fewer rows: text you filter and group by. (Here the fact is not narrower than the dimensions, so do not claim it.)
3. *Three roles for a column.* **Measure**: a number about the event that you add up. **Key**: points at a dimension. **Attribute**: describes something and is used after `GROUP BY` or in `WHERE`.
4. *The question test.* "Revenue **by** city **for** entire homes": the words after "by" and "for" are attributes. The thing you count or sum is the measure.
5. *A number can be an attribute.* `listings.nightly_price_vnd` describes the listing. Adding up the prices of 24 listings means nothing.
6. *Degenerate dimension.* `booking_id` stays in the fact table with no dimension of its own.

**Diagram.** One sentence, "revenue by city for entire homes", with arrows from its words to columns: `amount_vnd` in the fact, `city_name` and `room_type` in a dimension.

**Worked example.** The columns of `app.bookings` that are not in `classify_columns`, sorted into roles in a table.

### `classify_columns` (exercise) Sort columns into roles

**Goal.** Decide the role of nine source columns.

```sql scaffold
-- Exercise: sort columns into roles
--
-- Goal: decide what each source column becomes in a star schema.
--
-- Task:
--   Replace each '?' with one of
--     'measure'     a number about the booking that you add up
--     'key'         points at another table
--     'attribute'   describes a guest or a listing
--
-- Check it: press v.

CREATE OR REPLACE TABLE column_roles AS
SELECT * FROM (VALUES
  ('bookings.amount_vnd',        '?'),
  ('bookings.nights',            '?'),
  ('bookings.adults',            '?'),
  ('bookings.user_id',           '?'),
  ('bookings.listing_id',        '?'),
  ('listings.room_type',         '?'),
  ('listings.nightly_price_vnd', '?'),
  ('cities.region',              '?'),
  ('users.full_name',            '?')
) AS t (source_column, role);
```

```sql solution
CREATE OR REPLACE TABLE column_roles AS
SELECT * FROM (VALUES
  ('bookings.amount_vnd',        'measure'),
  ('bookings.nights',            'measure'),
  ('bookings.adults',            'measure'),
  ('bookings.user_id',           'key'),
  ('bookings.listing_id',        'key'),
  ('listings.room_type',         'attribute'),
  ('listings.nightly_price_vnd', 'attribute'),
  ('cities.region',              'attribute'),
  ('users.full_name',            'attribute')
) AS t (source_column, role);
```

```sql wrong treats every number as a measure
CREATE OR REPLACE TABLE column_roles AS
SELECT * FROM (VALUES ('bookings.amount_vnd','measure'),('bookings.nights','measure'),('bookings.adults','measure'),('bookings.user_id','key'),
 ('bookings.listing_id','key'),('listings.room_type','attribute'),('listings.nightly_price_vnd','measure'),('cities.region','attribute'),('users.full_name','attribute')) AS t (source_column, role);
```

**Verifier.** `unique` on `source_column`, then three `matches` rules with `hide`: one per source group (`bookings` numbers, `bookings` keys, everything else), so a wrong answer points at a group. The scaffold fails all three.

**Hints.**
1. Ask of each column: would I add it up over many bookings, follow it to another table, or group by it?
2. Three columns are measures, two are keys, four are attributes. One attribute is a number.
3. `amount_vnd`, `nights` and `adults` are measures. `user_id` and `listing_id` are keys. The other four, including `nightly_price_vnd`, are attributes.

### `star_schema` (lesson) The star schema

**Goal.** Draw a star schema, explain why dimensions are wide, and write the one query shape that answers most questions.

**Outline.**
1. *The shape.* One fact table in the middle, one join to each dimension.
2. *Flatten the dimension.* `listings` to `cities` to `countries` is a chain. Copy city, region and country onto the listing row. A dimension that keeps the chain is a **snowflake** schema (not the product): less repeated text, more joins.
3. *Repeating text is fine here.* 22 of the 24 listings repeat "Vietnam" (2 are in Singapore). Nobody edits these tables by hand; a rebuild sets every copy.
4. *The query shape.* `SELECT attributes, sum(measure) FROM fact JOIN dimension USING (key) GROUP BY attributes`.
5. *Facts keep rows as they are.* No filter on state when building the fact: cancelled bookings are facts too. The report filters.
6. *Names.* `dim_` and `fct_`, columns named for readers (`guest_id`, not `id`).
7. *Check the joins.* A dimension lists all its members. Row counts stay the same after each join. An inner join can lose bookings.

**Diagram.** Left: the chain bookings, listings, cities, countries. Right: `fct_bookings` joined to one wide `dim_listing`, with the city, region and country columns highlighted.

**Worked example.** Row 2 of `dim_listing`: Lake View Studio, entire home, Hanoi, North, Vietnam. Show the three source rows it came from.

### `dim_listing` (exercise) Build dim_listing

**Goal.** Flatten a chain of tables into one dimension.

```sql scaffold
-- Exercise: build dim_listing
--
-- Goal: everything a report needs to know about a listing, in one row.
--
-- Task:
--   Create the table dim_listing with one row per listing and the columns
--     listing_id          app.listings.id
--     title
--     room_type
--     nightly_price_vnd
--     city_name           from app.cities
--     region              from app.cities
--     country_name        from app.countries
--
-- Check it: press v. Expect 24 rows.

-- one row per listing
CREATE OR REPLACE TABLE dim_listing AS
SELECT id AS listing_id,
       title,
       room_type,
       nightly_price_vnd
FROM app.listings;
-- TODO: add the city, the region and the country
```

```sql solution
-- one row per listing
CREATE OR REPLACE TABLE dim_listing AS
SELECT l.id AS listing_id,
       l.title,
       l.room_type,
       l.nightly_price_vnd,
       c.city_name,
       c.region,
       co.country_name
FROM app.listings l
LEFT JOIN app.cities c     ON c.id = l.city_id
LEFT JOIN app.countries co ON co.country_code = c.country_code;
```

```sql wrong joins the hosts too, which repeats listings with two hosts
CREATE OR REPLACE TABLE dim_listing AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd, c.city_name, c.region, co.country_name
FROM app.listings l JOIN app.listing_hosts h ON h.listing_id = l.id
JOIN app.cities c ON c.id = l.city_id JOIN app.countries co USING (country_code);
```

**Verifier.** `columns`, `unique` on `listing_id`, `matches` on all rows. The scaffold fails because three columns are missing.

**Hints.**
1. Each listing has exactly one city, and each city has exactly one country. Two joins, and still 24 rows.
2. Join `app.cities` on `city_id`, then `app.countries` on `country_code`. Give every table an alias, because `id` exists in more than one of them.
3. `FROM app.listings l LEFT JOIN app.cities c ON c.id = l.city_id LEFT JOIN app.countries co ON co.country_code = c.country_code`, and add `c.city_name, c.region, co.country_name` to the SELECT list.

### `dim_guest` (exercise) Build dim_guest

**Goal.** Build a dimension with all members, including those with no facts.

```sql scaffold
-- Exercise: build dim_guest
--
-- Goal: one row for every person with an account, also if they never booked.
--
-- Task:
--   Create the table dim_guest with one row per user and the columns
--     guest_id        app.users.id
--     full_name
--     email
--     country_name    from app.countries
--     signed_up_on    the DATE part of signed_up_at
--
-- Tip: value::DATE turns a timestamp into a date and drops the time of day.
--
-- Check it: press v. Expect 80 rows.

-- one row per guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT DISTINCT u.id AS guest_id,
       u.full_name,
       u.email,
       u.country_code,
       u.signed_up_at
FROM app.users u
JOIN app.bookings b ON b.user_id = u.id;
-- TODO: this keeps only guests who booked, and two columns are not right yet
```

```sql solution
-- one row per guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT u.id AS guest_id,
       u.full_name,
       u.email,
       c.country_name,
       u.signed_up_at::DATE AS signed_up_on
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code;
```

```sql wrong keeps only guests with a booking
CREATE OR REPLACE TABLE dim_guest AS
SELECT DISTINCT u.id AS guest_id, u.full_name, u.email, c.country_name, u.signed_up_at::DATE AS signed_up_on
FROM app.users u JOIN app.countries c USING (country_code) JOIN app.bookings b ON b.user_id = u.id;
```

```sql wrong keeps the time of day
CREATE OR REPLACE TABLE dim_guest AS
SELECT u.id AS guest_id, u.full_name, u.email, c.country_name, u.signed_up_at AS signed_up_on
FROM app.users u LEFT JOIN app.countries c USING (country_code);
```

**Verifier.** `columns`, `unique` on `guest_id`, a `no_rows` rule for users that are missing, `matches` on all rows. The scaffold fails: two columns are missing, and it has only the 78 guests who booked.

**Hints.**
1. A dimension lists its members whether or not anything happened to them. Does `app.bookings` belong in this query?
2. Start from `app.users` alone and join `app.countries` for the name. `signed_up_at::DATE` drops the time.
3. `SELECT u.id AS guest_id, u.full_name, u.email, c.country_name, u.signed_up_at::DATE AS signed_up_on FROM app.users u LEFT JOIN app.countries c ON c.country_code = u.country_code;`

### `fct_bookings` (exercise) Build fct_bookings

**Goal.** Build a transaction fact table with one row for every booking.

```sql scaffold
-- Exercise: build fct_bookings
--
-- Goal: the fact table in the middle of the star.
--
-- Task:
--   Create the table fct_bookings with one row per booking, in every state,
--   and the columns
--     booking_id    app.bookings.id
--     guest_id      app.bookings.user_id
--     listing_id
--     booked_on     the DATE part of created_at
--     check_in_on   app.bookings.check_in
--     platform
--     state
--     nights
--     guests        adults + children + babies
--     amount_vnd
--
--   Keep bookings whose user_id is empty or belongs to a deleted account.
--   Stage 3 gives them a proper home.
--
-- Tip: value::DATE turns a timestamp into a date and drops the time of day.
--
-- Check it: press v. Expect 400 rows that add up to 1,306,100,000.

-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       u.id AS guest_id,
       b.listing_id,
       b.amount_vnd
FROM app.bookings b
JOIN app.users u ON u.id = b.user_id;
-- TODO: some bookings are gone, and columns are missing
```

```sql solution
-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT id               AS booking_id,
       user_id          AS guest_id,
       listing_id,
       created_at::DATE AS booked_on,
       check_in         AS check_in_on,
       platform,
       state,
       nights,
       adults + children + babies AS guests,
       amount_vnd
FROM app.bookings;
```

```sql wrong an inner join to users drops 24 bookings
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id, b.user_id AS guest_id, listing_id, created_at::DATE AS booked_on, check_in AS check_in_on, platform, state, nights,
  adults + children + babies AS guests, amount_vnd
FROM app.bookings b JOIN app.users u ON u.id = b.user_id;
```

**Verifier.** `columns`, `unique` on `booking_id`, `relationship` from `listing_id` to `dim_listing`, `matches` on the row count and total amount, `matches` on all rows. The scaffold fails: columns are missing and the inner join drops 24 bookings (9 with no user, 15 from deleted accounts).

**Hints.**
1. Everything you need is already in `app.bookings`. A join to `app.users` adds nothing and can drop rows.
2. Remove the join and rename the columns. `created_at::DATE` gives the day. Add the three guest counts together.
3. Select from `app.bookings` only: `id AS booking_id, user_id AS guest_id, listing_id, created_at::DATE AS booked_on, check_in AS check_in_on, platform, state, nights, adults + children + babies AS guests, amount_vnd`.

### `star_question` (exercise) Ask the star a question

**Goal.** Answer a question with one fact, one dimension and one `GROUP BY`.

```sql scaffold
-- Exercise: ask the star a question
--
-- Goal: which region and room type earn the most?
--
-- Your tables fct_bookings, dim_listing and dim_guest exist already.
--
-- Task:
--   Create the table region_revenue from the star (not from app tables), for
--   bookings with state 'checked_out', with the columns
--     region
--     room_type
--     bookings      number of bookings
--     nights        total nights
--     revenue_vnd   total amount_vnd
--
-- Check it: press v. Compare the length of this query with app_question.

CREATE OR REPLACE TABLE region_revenue AS
SELECT region,
       room_type
FROM dim_listing;
-- TODO: start from the fact, join the dimension, filter, and add the measures
```

```sql solution
CREATE OR REPLACE TABLE region_revenue AS
SELECT l.region,
       l.room_type,
       count(*)          AS bookings,
       sum(f.nights)     AS nights,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.region, l.room_type;
```

```sql wrong counts every state except cancelled
CREATE OR REPLACE TABLE region_revenue AS
SELECT l.region, l.room_type, count(*) AS bookings, sum(f.nights) AS nights, sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f JOIN dim_listing l USING (listing_id) WHERE f.state <> 'cancelled' GROUP BY ALL;
```

**Verifier.** Setup builds `dim_listing`, `dim_guest` and `fct_bookings`. Rules: `columns`, `unique` on `region, room_type`, `matches` on all rows. The scaffold fails: three columns are missing and it has 24 rows, one per listing.

**Hints.**
1. The measures live in `fct_bookings` and the words to group by live in `dim_listing`. One join connects them.
2. `FROM fct_bookings f JOIN dim_listing l USING (listing_id)`, a `WHERE` on the state, then `GROUP BY` the two attributes.
3. Select `l.region, l.room_type, count(*) AS bookings, sum(f.nights) AS nights, sum(f.amount_vnd) AS revenue_vnd`, with `WHERE f.state = 'checked_out'` and `GROUP BY l.region, l.room_type`.

### Quiz topics (Stage 2)

1. Fact or dimension, for four example tables.
2. Measure, key or attribute, for one column.
3. Why a listing's nightly price is an attribute.
4. Star against snowflake schema: what differs.
5. Which row counts must not change when you join a dimension to a fact.
6. What an inner join to users does to bookings from deleted accounts.
7. Why a dimension includes guests who never booked.
8. What a degenerate dimension is.

## Stage 3 — Keys and dates

### `surrogate_keys` (lesson) Surrogate keys and the unknown member

**Goal.** Give a dimension its own key, and give facts with no match a row to point at.

**Outline.**
1. *Two kinds of key.* A **natural key** comes from the source (`users.id`). A **surrogate key** is a number your model makes up (`guest_key`). It has no meaning.
2. *Why make one.* Two source systems can use the same id. Stage 5 needs several rows for one listing, so `listing_id` stops being unique. And you need a key for "we do not know".
3. *How.* `row_number() OVER (ORDER BY ...)`. The course orders guests by `email`, so that `guest_key` and `guest_id` differ and a mix-up shows at once.
4. *The unknown member.* One extra row with key `-1` and text such as `Unknown`. A fact with no match gets `-1`, never NULL.
5. *Why not NULL.* An inner join drops NULL keys, so the total of a report changes with the join. With `-1`, every fact finds a row.
6. *Look the key up.* When you load the fact, `LEFT JOIN` the dimension on the natural key and write `coalesce(guest_key, -1)`.
7. *Rebuilds.* `row_number()` over a full rebuild can hand out different numbers when rows are added, so rebuild the facts in the same run. Real pipelines keep old keys (Stage 6) or hash the natural key.

**Diagram.** Three bookings: one with user 5, one with an empty user, one with user 82. Arrows from each into `dim_guest`: the first to a real row, the other two to the row `-1 Unknown`.

**Worked example.** The total amount through an inner join on `guest_id` against the total through `guest_key`: 1,224,550,000 against 1,306,100,000.

### `dim_guest_keyed` (exercise) Add a surrogate key and an unknown guest

**Goal.** Build a dimension with a surrogate key and an unknown member.

```sql scaffold
-- Exercise: add a surrogate key and an unknown guest
--
-- Goal: rebuild dim_guest with its own key and a row for "we do not know".
--
-- Task:
--   Create the table dim_guest with the columns
--     guest_key      1, 2, 3, ... in the order of email
--     guest_id       the app's id
--     full_name
--     country_name
--   and one extra row for unknown guests:
--     -1, NULL, 'Unknown', 'Unknown'
--
-- Check it: press v. Expect 81 rows.

-- one row per guest, plus the unknown guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT u.id AS guest_key,
       u.id AS guest_id,
       u.full_name,
       c.country_name
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code;
-- TODO: make a real surrogate key with row_number(), and add the unknown row
```

```sql solution
-- one row per guest, plus the unknown guest
CREATE OR REPLACE TABLE dim_guest AS
SELECT row_number() OVER (ORDER BY u.email) AS guest_key,
       u.id AS guest_id,
       u.full_name,
       c.country_name
FROM app.users u
LEFT JOIN app.countries c ON c.country_code = u.country_code
UNION ALL
SELECT -1, NULL, 'Unknown', 'Unknown';
```

```sql wrong forgets the unknown row
CREATE OR REPLACE TABLE dim_guest AS
SELECT row_number() OVER (ORDER BY u.email) AS guest_key, u.id AS guest_id, u.full_name, c.country_name
FROM app.users u LEFT JOIN app.countries c USING (country_code);
```

**Verifier.** `columns`, `unique` on `guest_key`, `matches` on the row `-1` (`Unknown` in both text columns), `matches` on the descriptive columns, `matches` on `guest_key, guest_id` (the order is fixed by the task). The scaffold fails: no `-1` row, and the key is only a copy of the app's id.

**Hints.**
1. A window function can number the rows: which one gives 1, 2, 3 with no gaps? And how do you put one extra row under a query result?
2. `row_number() OVER (ORDER BY u.email) AS guest_key` makes the key. `UNION ALL SELECT -1, NULL, 'Unknown', 'Unknown'` adds the row.
3. Replace the first `u.id AS guest_key` with `row_number() OVER (ORDER BY u.email) AS guest_key`, remove the `;` after the join, and add `UNION ALL SELECT -1, NULL, 'Unknown', 'Unknown';`.

### `fct_guest_key` (exercise) Look up keys while loading the fact

**Goal.** Replace natural keys in the fact with surrogate keys, with no fact lost.

```sql scaffold
-- Exercise: look up keys while loading the fact
--
-- Goal: fct_bookings points at dim_guest with guest_key, and every booking
-- finds a guest, even if the guest is unknown.
--
-- Your new dim_guest and dim_listing exist already.
--
-- Task:
--   Create the table fct_bookings with one row per booking and the columns
--     booking_id
--     guest_key           from dim_guest; -1 when there is no match
--     listing_id
--     booked_date_key     the booking day as a number, such as 20200104
--     check_in_date_key   the check_in day in the same form
--     platform, state, nights, amount_vnd
--     guests              adults + children + babies
--
-- Tip: strftime(d, '%Y%m%d')::INTEGER turns a date into a number like 20200104.
--
-- Check it: press v. Expect 400 rows, 24 of them with guest_key -1.

-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       g.guest_key,
       b.listing_id,
       b.platform,
       b.state,
       b.nights,
       b.adults + b.children + b.babies AS guests,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id;
-- TODO: no NULL in guest_key, and add the two date keys
```

```sql solution
-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       coalesce(g.guest_key, -1) AS guest_key,
       b.listing_id,
       strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
       strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
       b.platform,
       b.state,
       b.nights,
       b.adults + b.children + b.babies AS guests,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id;
```

```sql wrong puts the app id in guest_key
CREATE OR REPLACE TABLE fct_bookings AS
SELECT id AS booking_id, coalesce(user_id, -1) AS guest_key, listing_id, strftime(created_at, '%Y%m%d')::INTEGER AS booked_date_key,
  strftime(check_in, '%Y%m%d')::INTEGER AS check_in_date_key, platform, state, nights, adults + children + babies AS guests, amount_vnd FROM app.bookings;
```

```sql wrong an inner join drops the unknown guests
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id, g.guest_key, listing_id, strftime(created_at, '%Y%m%d')::INTEGER AS booked_date_key,
  strftime(check_in, '%Y%m%d')::INTEGER AS check_in_date_key, platform, state, nights, adults + children + babies AS guests, amount_vnd
FROM app.bookings b JOIN dim_guest g ON g.guest_id = b.user_id;
```

**Verifier.** `columns`, `unique` on `booking_id`, `relationship` from `guest_key` to `dim_guest`, `matches` on booking and `guest_id` read through the dimension (never the key value alone), `matches` on the other columns. The scaffold fails: 24 rows have NULL in `guest_key` and the date keys are missing.

**Hints.**
1. The LEFT JOIN keeps all bookings, but gives NULL where there is no guest. Which function replaces NULL with another value?
2. `coalesce(g.guest_key, -1) AS guest_key` handles both the empty `user_id` and the deleted accounts. The date keys come from `strftime`.
3. Add `coalesce(g.guest_key, -1) AS guest_key`, `strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key` and `strftime(b.check_in, '%Y%m%d')::INTEGER AS check_in_date_key`.

### `date_dimension` (lesson) The date dimension

**Goal.** Explain why a model has a table of dates, and use one date table for several dates in a fact.

**Outline.**
1. *A table with one row per day.* Year, quarter, month, month name, day name, weekend flag, and later things SQL cannot compute: public holidays, the company's fiscal year.
2. *Why not functions in every query.* Everyone gets the same definition of a weekend, and days with no bookings still exist.
3. *The date key.* A whole number such as `20200104`. Readable, sorts correctly, and an exception to "surrogate keys have no meaning".
4. *Build it.* `generate_series(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY)`. The end is included; `range` leaves it out. Both return TIMESTAMP values, so cast to DATE.
5. *Weekend in DuckDB.* `isodow` gives Monday 1 to Sunday 7. `dayofweek` gives Sunday 0 to Saturday 6. Use `isodow(d) IN (6, 7)`.
6. *Role-playing.* A booking has two dates: booked and check-in. Join `dim_date` twice with two aliases. One table, two roles.

**Diagram.** One `dim_date` table drawn once, with two arrows from `fct_bookings` labelled `booked_date_key` and `check_in_date_key`.

**Worked example.** 2020-01-04: key 20200104, Saturday, weekend, quarter 1. Then the same row found from booking 44 through the booked role.

### `dim_date` (exercise) Build dim_date

**Goal.** Generate a complete date dimension.

```sql scaffold
-- Exercise: build dim_date
--
-- Goal: one row for every day of 2019 and 2020.
--
-- Task:
--   Create the table dim_date with the columns
--     date_key     a number such as 20200104
--     full_date    DATE
--     year         2020
--     quarter      1 to 4
--     month        1 to 12
--     month_name   'January'
--     day_name     'Saturday'
--     is_weekend   true on Saturday and Sunday
--   from 2019-01-01 up to and including 2020-12-31.
--
-- Tip: year(), quarter(), month(), monthname(), dayname() and isodow() all take a date.
--
-- Check it: press v. Expect 731 rows (2020 was a leap year).

-- one row per day
CREATE OR REPLACE TABLE dim_date AS
WITH days AS (
  SELECT d::DATE AS full_date
  FROM range(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY) AS t (d)
)
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key,
       full_date
FROM days;
-- TODO: one day is missing, and so are six columns
```

```sql solution
-- one row per day
CREATE OR REPLACE TABLE dim_date AS
WITH days AS (
  SELECT d::DATE AS full_date
  FROM generate_series(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY) AS t (d)
)
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key,
       full_date,
       year(full_date)            AS year,
       quarter(full_date)         AS quarter,
       month(full_date)           AS month,
       monthname(full_date)       AS month_name,
       dayname(full_date)         AS day_name,
       isodow(full_date) IN (6, 7) AS is_weekend
FROM days;
```

```sql wrong uses dayofweek, where 6 is Saturday and 7 does not exist
CREATE OR REPLACE TABLE dim_date AS
WITH days AS (SELECT d::DATE AS full_date FROM generate_series(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY) AS t (d))
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key, full_date, year(full_date) AS year, quarter(full_date) AS quarter, month(full_date) AS month,
  monthname(full_date) AS month_name, dayname(full_date) AS day_name, dayofweek(full_date) IN (6, 7) AS is_weekend FROM days;
```

```sql wrong leaves out the last day
CREATE OR REPLACE TABLE dim_date AS
WITH days AS (SELECT d::DATE AS full_date FROM range(DATE '2019-01-01', DATE '2020-12-31', INTERVAL 1 DAY) AS t (d))
SELECT strftime(full_date, '%Y%m%d')::INTEGER AS date_key, full_date, year(full_date) AS year, quarter(full_date) AS quarter, month(full_date) AS month,
  monthname(full_date) AS month_name, dayname(full_date) AS day_name, isodow(full_date) IN (6, 7) AS is_weekend FROM days;
```

**Verifier.** `columns`, `unique` on `date_key`, `unique` on `full_date`, `matches` on the first day, last day and row count, `matches` on `full_date, is_weekend`, `matches` on all columns. The scaffold fails: six columns are missing and 2020-12-31 is not there.

**Hints.**
1. Look up what `range` does with its end value. Then add one column per line; each has a function with nearly the same name.
2. `generate_series` includes the end date. For the weekend, `isodow` returns 6 for Saturday and 7 for Sunday.
3. Change `range` to `generate_series`. Then add `year(full_date) AS year, quarter(full_date) AS quarter, month(full_date) AS month, monthname(full_date) AS month_name, dayname(full_date) AS day_name, isodow(full_date) IN (6, 7) AS is_weekend`.

### `role_playing_dates` (exercise) One date table, two roles

**Goal.** Join the date dimension twice in one query.

```sql scaffold
-- Exercise: one date table, two roles
--
-- Goal: for each month of 2020 in which people booked, how many of the
-- bookings start on a weekend?
--
-- fct_bookings and dim_date exist already.
--
-- Task:
--   Create the table weekend_starts for bookings made in 2020 that are not
--   cancelled, with the columns
--     booked_month        1 to 6, from the day of booking
--     starts_on_weekend   true or false, from the day of check-in
--     bookings            number of bookings
--
-- Check it: press v. Expect 12 rows.

CREATE OR REPLACE TABLE weekend_starts AS
SELECT d.month      AS booked_month,
       d.is_weekend AS starts_on_weekend,
       count(*)     AS bookings
FROM fct_bookings f
JOIN dim_date d ON d.date_key = f.booked_date_key
WHERE d.year = 2020
  AND f.state <> 'cancelled'
GROUP BY d.month, d.is_weekend;
-- TODO: the weekend flag must come from the check-in date
```

```sql solution
CREATE OR REPLACE TABLE weekend_starts AS
SELECT booked.month        AS booked_month,
       check_in.is_weekend AS starts_on_weekend,
       count(*)            AS bookings
FROM fct_bookings f
JOIN dim_date AS booked   ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key
WHERE booked.year = 2020
  AND f.state <> 'cancelled'
GROUP BY booked.month, check_in.is_weekend;
```

```sql wrong uses the check-in month
CREATE OR REPLACE TABLE weekend_starts AS
SELECT d.month AS booked_month, d.is_weekend AS starts_on_weekend, count(*) AS bookings
FROM fct_bookings f JOIN dim_date d ON d.date_key = f.check_in_date_key
WHERE d.year = 2020 AND f.state <> 'cancelled' GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `booked_month, starts_on_weekend`, `matches` on all rows. The scaffold runs and has the right shape, but it splits by the weekday of booking, so the counts are wrong.

**Hints.**
1. The query has one copy of `dim_date`, tied to the booking day. You need a second copy tied to the check-in day.
2. Join `dim_date` again under another alias, on `f.check_in_date_key`. Take `month` and `year` from the first copy and `is_weekend` from the second.
3. `JOIN dim_date AS booked ON booked.date_key = f.booked_date_key JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key`, then select `booked.month` and `check_in.is_weekend` and group by both.

### Quiz topics (Stage 3)

1. Natural key against surrogate key.
2. One reason a natural key is not enough.
3. What the row with key `-1` is for.
4. What an inner join does to a NULL key.
5. Why `dim_date` has days with no bookings.
6. `range` against `generate_series`: which includes the end.
7. `isodow` values for Saturday and Sunday.
8. What role-playing means for `dim_date`.

## Stage 4 — Fan-out and double counting

### `fan_out` (lesson) Fan-out: when a join repeats your numbers

**Goal.** Predict when a join multiplies rows and spot the damage in a total.

**Outline.**
1. *What happens.* Join bookings to payments. A booking with a deposit and a balance now fills two rows, and its amount is on both. `sum(amount_vnd)` counts it twice. This is **fan-out**.
2. *The rule.* Joining from a fact to a table is safe when the join column is unique in that table (many-to-one). It repeats fact rows when the column repeats there (one-to-many).
3. *Detect it.* Compare `count(*)` before and after the join. Compare the total with the total of the fact alone.
4. *It also hides.* Bookings with no payment vanish in an inner join, so a wrong total can look close to the right one.
5. *`SUM(DISTINCT ...)` is not a fix.* Two different bookings with the same amount are counted once.
6. *Two facts through one dimension.* Listing to bookings and listing to tickets, joined in one query: listing 21 has 3 bookings and 3 tickets, which make 9 rows. Also called a chasm trap.

**Diagram.** Booking 2 with amount 3,000,000 on the left, its two payments (900,000 and 2,100,000) on the right, and the joined result with 3,000,000 written twice, total 6,000,000, crossed out.

**Worked example.** Booking 2: amount 3,000,000, a deposit of 900,000 and a balance of 2,100,000. Show the three small results: the booking, its two payments, the join.

### `fix_the_total` (exercise) Fix a report that counts twice

**Goal.** Remove fan-out by bringing the second table to the grain of the first.

```sql scaffold
-- Exercise: fix a report that counts twice
--
-- Goal: per platform, how much was booked and how much money came in?
--
-- fct_bookings and dim_date exist already. app.payments has one row per payment.
--
-- Task:
--   The query below runs, but booked_vnd is wrong: a booking with two payments
--   is counted twice, and a booking with none is missing.
--   Fix it. Create the table platform_money for bookings that are not
--   cancelled, with the columns
--     platform
--     booked_vnd     total amount_vnd of the bookings
--     received_vnd   total of their payments
--
-- Check it: press v. booked_vnd adds up to 1,128,850,000.

CREATE OR REPLACE TABLE platform_money AS
SELECT f.platform,
       sum(f.amount_vnd) AS booked_vnd,
       sum(p.amount_vnd) AS received_vnd
FROM fct_bookings f
JOIN app.payments p ON p.booking_id = f.booking_id
WHERE f.state <> 'cancelled'
GROUP BY f.platform;
```

```sql solution
CREATE OR REPLACE TABLE platform_money AS
WITH paid AS (            -- one row per booking, so the join below cannot repeat a booking
  SELECT booking_id, sum(amount_vnd) AS received_vnd
  FROM app.payments
  GROUP BY booking_id
)
SELECT f.platform,
       sum(f.amount_vnd)      AS booked_vnd,
       sum(paid.received_vnd) AS received_vnd
FROM fct_bookings f
LEFT JOIN paid ON paid.booking_id = f.booking_id
WHERE f.state <> 'cancelled'
GROUP BY f.platform;
```

```sql wrong SUM(DISTINCT) merges bookings with the same amount
CREATE OR REPLACE TABLE platform_money AS
SELECT f.platform, sum(DISTINCT f.amount_vnd) AS booked_vnd, sum(p.amount_vnd) AS received_vnd
FROM fct_bookings f LEFT JOIN app.payments p ON p.booking_id = f.booking_id
WHERE f.state <> 'cancelled' GROUP BY f.platform;
```

```sql wrong an inner join loses unpaid bookings
CREATE OR REPLACE TABLE platform_money AS
WITH paid AS (SELECT booking_id, sum(amount_vnd) AS received_vnd FROM app.payments GROUP BY booking_id)
SELECT f.platform, sum(f.amount_vnd) AS booked_vnd, sum(paid.received_vnd) AS received_vnd
FROM fct_bookings f JOIN paid USING (booking_id) WHERE f.state <> 'cancelled' GROUP BY f.platform;
```

**Verifier.** `columns`, `unique` on `platform`, `matches` on `platform, booked_vnd`, `matches` on `platform, received_vnd`. Two rules, so the learner sees which side is wrong. The scaffold fails the first: `received_vnd` is right and `booked_vnd` is not.

**Hints.**
1. What is the grain of `app.payments`? The join would be safe if it had one row per booking.
2. Sum the payments per booking in a CTE first. Then `LEFT JOIN` the CTE, so that bookings with no payment stay.
3. `WITH paid AS (SELECT booking_id, sum(amount_vnd) AS received_vnd FROM app.payments GROUP BY booking_id)`, then `LEFT JOIN paid ON paid.booking_id = f.booking_id` and `sum(paid.received_vnd)`.

### `two_facts` (exercise) Two facts in one report

**Goal.** Combine two facts that share a dimension without multiplying them.

```sql scaffold
-- Exercise: two facts in one report
--
-- Goal: for every listing, its bookings, its revenue and its support tickets.
--
-- fct_bookings and dim_listing exist already. app.tickets has one row per ticket.
--
-- Task:
--   Create the table listing_activity with one row per listing, for all 24
--   listings, and the columns
--     listing_id
--     title
--     bookings      number of bookings, any state (0 when none)
--     booked_vnd    total amount_vnd of those bookings (0 when none)
--     tickets       number of tickets (0 when none)
--
-- Check it: press v. bookings adds up to 400 and tickets to 70.

-- one row per listing
CREATE OR REPLACE TABLE listing_activity AS
SELECT l.listing_id,
       l.title,
       count(f.booking_id)            AS bookings,
       coalesce(sum(f.amount_vnd), 0) AS booked_vnd,
       count(t.id)                    AS tickets
FROM dim_listing l
LEFT JOIN fct_bookings f ON f.listing_id = l.listing_id
LEFT JOIN app.tickets t  ON t.listing_id = l.listing_id
GROUP BY l.listing_id, l.title;
-- TODO: every booking of a listing now meets every ticket of that listing
```

```sql solution
-- one row per listing
CREATE OR REPLACE TABLE listing_activity AS
WITH b AS (
  SELECT listing_id, count(*) AS bookings, sum(amount_vnd) AS booked_vnd
  FROM fct_bookings
  GROUP BY listing_id
), t AS (
  SELECT listing_id, count(*) AS tickets
  FROM app.tickets
  GROUP BY listing_id
)
SELECT l.listing_id,
       l.title,
       coalesce(b.bookings, 0)   AS bookings,
       coalesce(b.booked_vnd, 0) AS booked_vnd,
       coalesce(t.tickets, 0)    AS tickets
FROM dim_listing l
LEFT JOIN b ON b.listing_id = l.listing_id
LEFT JOIN t ON t.listing_id = l.listing_id;
```

```sql wrong COUNT(DISTINCT) repairs the counts but not the sum
CREATE OR REPLACE TABLE listing_activity AS
SELECT l.listing_id, l.title, count(DISTINCT f.booking_id) AS bookings, coalesce(sum(f.amount_vnd), 0) AS booked_vnd, count(DISTINCT t.id) AS tickets
FROM dim_listing l LEFT JOIN fct_bookings f USING (listing_id) LEFT JOIN app.tickets t ON t.listing_id = l.listing_id GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `listing_id`, `matches` on the three totals, `matches` on all rows. The scaffold runs with 24 rows, but its totals are far too high.

**Hints.**
1. The scaffold is right for a listing with no tickets. What happens to the other numbers when a listing has three tickets? What does `tickets` count when a listing has one?
2. Count each fact on its own first: one CTE for bookings and one for tickets, each with one row per listing. Then join both to `dim_listing`.
3. `WITH b AS (SELECT listing_id, count(*) AS bookings, sum(amount_vnd) AS booked_vnd FROM fct_bookings GROUP BY listing_id), t AS (SELECT listing_id, count(*) AS tickets FROM app.tickets GROUP BY listing_id)`, then LEFT JOIN both and wrap each number in `coalesce(..., 0)`.

### `safe_aggregation` (lesson) Numbers you can add, and numbers you cannot

**Goal.** Know which numbers survive being summed again, and recompute the ones that do not.

**Outline.**
1. *Additive.* `amount_vnd` and `nights` can be summed over any dimension.
2. *Ratios are not additive.* Store the top and the bottom, divide at the end: `sum(amount_vnd) / sum(nights)`. The average of averages gives a 1-night stay the same weight as a 6-night stay.
3. *Distinct counts are not additive.* A guest who books in January and in March counts once in each month and once, not twice, in the quarter. Count again from the fact.
4. *Division in DuckDB.* `7 / 2` is `3.5`; `7 // 2` is `3`. `10 / 0` gives `inf`, not an error, so write `/ nullif(x, 0)`.
5. *Aggregate some rows only.* `count(*) FILTER (WHERE state = 'cancelled')` counts only the rows that pass the test, and leaves the other columns of the query alone. The next exercise and Stage 7 use it.
6. *A checklist before you publish a number.* Say the grain. Check row counts around each join. Compare with the fact's own total.

**Diagram.** Two stays: bookings 109 and 55. The average of their two rates is 1,200,000, the true price per night is 750,000.

**Worked example.** Distinct guests per month for January to March 2020, their sum, and the distinct count for the quarter. Real values: 29, 33, 47, sum 109, quarter 60 (known guests only, by booking date, cancelled bookings included).

### `rate_per_night` (exercise) An average that is right

**Goal.** Compute a ratio from summed parts.

```sql scaffold
-- Exercise: an average that is right
--
-- Goal: what does one night cost on average, per room type, and how many
-- different guests stayed?
--
-- fct_bookings, dim_listing and dim_guest exist already.
--
-- Task:
--   Create the table room_type_rates for bookings with state 'checked_out',
--   with the columns
--     room_type
--     vnd_per_night     total amount divided by total nights
--     guests            how many different known guests stayed
--                       (leave out guest_key -1)
--
-- Check it: press v. Expect 3 rows.

CREATE OR REPLACE TABLE room_type_rates AS
SELECT l.room_type,
       avg(f.amount_vnd / f.nights) AS vnd_per_night,
       count(f.guest_key)           AS guests
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.room_type;
-- TODO: long stays must weigh more than short ones, and one guest counts once
```

```sql solution
CREATE OR REPLACE TABLE room_type_rates AS
SELECT l.room_type,
       sum(f.amount_vnd) / sum(f.nights) AS vnd_per_night,
       count(DISTINCT f.guest_key) FILTER (WHERE f.guest_key <> -1) AS guests
FROM fct_bookings f
JOIN dim_listing l USING (listing_id)
WHERE f.state = 'checked_out'
GROUP BY l.room_type;
```

```sql wrong counts the unknown guest as one person
CREATE OR REPLACE TABLE room_type_rates AS
SELECT l.room_type, sum(f.amount_vnd) / sum(f.nights) AS vnd_per_night, count(DISTINCT f.guest_key) AS guests
FROM fct_bookings f JOIN dim_listing l USING (listing_id) WHERE f.state = 'checked_out' GROUP BY ALL;
```

```sql wrong filters the unknown guest out of the money too
CREATE OR REPLACE TABLE room_type_rates AS
SELECT l.room_type, sum(f.amount_vnd) / sum(f.nights) AS vnd_per_night, count(DISTINCT f.guest_key) AS guests
FROM fct_bookings f JOIN dim_listing l USING (listing_id) WHERE f.state = 'checked_out' AND f.guest_key <> -1 GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `room_type`, `matches` on `room_type, round(vnd_per_night)` (whole dong, so rounding in the learner's query is fine), `matches` on `room_type, guests`. The scaffold runs and fails both.

**Hints.**
1. Total money divided by total nights is one division, done once per group.
2. `sum(f.amount_vnd) / sum(f.nights)`. For guests use `count(DISTINCT ...)`, and leave `-1` out of that count only, not out of the whole query.
3. `count(DISTINCT f.guest_key) FILTER (WHERE f.guest_key <> -1) AS guests` leaves the unknown guest out of the count and keeps their money in the rate.

### Quiz topics (Stage 4)

1. Which join repeats fact rows, given two table descriptions.
2. The total after a join, from a tiny example.
3. Why `SUM(DISTINCT amount)` is wrong.
4. Joining two facts through a shared dimension: how many rows come out.
5. The fix: aggregate first, then join.
6. Average of averages against total divided by total.
7. Why monthly distinct guests cannot be summed to a quarter.
8. What `10 / 0` returns in DuckDB, and what `nullif` changes.

## Stage 5 — Changing dimensions

### `scd_types` (lesson) When a dimension changes

**Goal.** Choose between overwriting a changed value and keeping its history.

**Outline.**
1. *Things change.* Listing 8 was a private room, then became an entire home on 2020-02-01. A **slowly changing dimension** (SCD) is a dimension with values that change now and then.
2. *Type 1: overwrite.* The dimension shows only today. Old bookings are now reported under the new value. Right for corrections, such as a typo in a title.
3. *Type 2: add a row.* Keep the old row, close it, add a new one. Old bookings keep the value they were made with. Right when the change is real and reports need the past.
4. *Decide per column.* Ask the person who uses the report: "should last year's numbers change when this changes?"
5. *Name the others in one line.* Type 0 never changes. Type 3 keeps one previous value in an extra column.
6. *Type 1 in SQL.* `UPDATE ... FROM` for rows that exist, then `INSERT` for new ones. Or `MERGE INTO`, which does both.

**Diagram.** Listing 8 before and after 2020-02-01. Left: type 1, one row with "private room" crossed out and "entire home" written over it. Right: type 2, two rows with dates. Both as of 2020-02-01; the change on 2020-05-20 adds a third row, and the text says so.

**Worked example.** The three rows of listing 8 in `app.listing_changes`: 600,000, then 700,000, then 900,000.

### `scd_type1` (exercise) Type 1: overwrite and add

**Goal.** Bring a dimension up to date with today's export, safely, any number of times.

```sql scaffold
-- Exercise: type 1, overwrite and add
--
-- Goal: it is 2020-07-01. A new export of the listings arrived. Update
-- dim_listing so that it shows the new values, and add the new listing.
--
-- dim_listing (24 rows, one per listing) exists already.
--
-- Task:
--   1. UPDATE dim_listing: set room_type and nightly_price_vnd to the values
--      in the view incoming, for every listing that is in both.
--   2. INSERT the listings that are in incoming but not in dim_listing.
--   Listing 24 is no longer in the export. Keep its row: old bookings and
--   reports may need it. So do not rebuild the table from the export.
--   The check runs your file twice. The second run must change nothing.
--
-- Check it: press v. Expect 25 rows.

-- the new export, already in the shape of dim_listing
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd,
       c.city_name, c.region, co.country_name
FROM app.listings_20200701 l
JOIN app.cities c     ON c.id = l.city_id
JOIN app.countries co ON co.country_code = c.country_code;

-- TODO 1: UPDATE dim_listing ... FROM incoming ...

-- TODO 2: INSERT INTO dim_listing SELECT ... FROM incoming ...
```

```sql solution
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd,
       c.city_name, c.region, co.country_name
FROM app.listings_20200701 l
JOIN app.cities c     ON c.id = l.city_id
JOIN app.countries co ON co.country_code = c.country_code;

UPDATE dim_listing
SET room_type         = incoming.room_type,
    nightly_price_vnd = incoming.nightly_price_vnd
FROM incoming
WHERE incoming.listing_id = dim_listing.listing_id;

INSERT INTO dim_listing
SELECT listing_id, title, room_type, nightly_price_vnd, city_name, region, country_name
FROM incoming
WHERE listing_id NOT IN (SELECT listing_id FROM dim_listing);
```

```sql wrong rebuilds the table from the export, which loses listing 24
CREATE OR REPLACE TABLE dim_listing AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd, c.city_name, c.region, co.country_name
FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id JOIN app.countries co USING (country_code);
```

```sql wrong inserts every listing again
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, l.room_type, l.nightly_price_vnd, c.city_name, c.region, co.country_name
FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id JOIN app.countries co USING (country_code);
INSERT INTO dim_listing SELECT * FROM incoming;
```

```sql wrong updates but never adds the new listing
CREATE OR REPLACE VIEW incoming AS SELECT * FROM app.listings_20200701;
UPDATE dim_listing SET room_type = i.room_type, nightly_price_vnd = i.nightly_price_vnd FROM incoming i WHERE i.id = dim_listing.listing_id;
```

**Verifier.** Setup builds `dim_listing` from Stage 2. Rules: `unique` on `listing_id`, `matches` on all rows, `rerun`, then the same two rules again. Listing 24 is missing from the export on purpose, so a rebuild from the export fails. The scaffold runs (it creates the view) and fails `matches`: 3 listings are out of date and listing 25 is missing.

**Hints.**
1. Two statements, one for each kind of row: listings you already have, and listings you have not seen before.
2. `UPDATE dim_listing SET ... FROM incoming WHERE` the ids match. For the insert, keep only ids that are `NOT IN (SELECT listing_id FROM dim_listing)`; that also makes the second run safe.
3. `UPDATE dim_listing SET room_type = incoming.room_type, nightly_price_vnd = incoming.nightly_price_vnd FROM incoming WHERE incoming.listing_id = dim_listing.listing_id;` then `INSERT INTO dim_listing SELECT * FROM incoming WHERE listing_id NOT IN (SELECT listing_id FROM dim_listing);`

### `scd_type2` (lesson) Type 2: rows with a lifetime

**Goal.** Read and build a history table with `valid_from`, `valid_to` and `is_current`.

**Outline.**
1. *New columns.* `valid_from`, `valid_to`, `is_current`, and a surrogate key per **version**, because `listing_id` now repeats.
2. *Half-open ranges.* A version is valid from `valid_from` up to, but not including, `valid_to`. The next version starts on exactly that day. No gap and no overlap.
3. *The test for one day.* `d >= valid_from AND d < valid_to`. `BETWEEN` includes both ends, so on the day of a change it finds two versions.
4. *The open end.* The current version has no end yet. Either NULL, or a day far away such as `9999-12-31`. This course uses `9999-12-31` in its own tables, because a comparison with NULL is never true.
5. *When you meet NULL.* `d < coalesce(valid_to, DATE '9999-12-31')`.
6. *Build it from a change log.* `lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on)` gives the start of the next version, which is the end of this one. The third argument of `lead` is the value to use when there is no next row.

**Diagram.** A timeline for listing 8 with three bars: 600,000 private room, 700,000 entire home, 900,000 entire home with an arrow to the right labelled 9999-12-31. A filled dot at each start, an open dot at each end.

**Worked example.** Listing 8's three versions as they come out of `scd2_build`, then "which version on 2020-02-01?" answered with `BETWEEN` (two rows) and with the half-open test (one row).

### `scd2_build` (exercise) Build a history table

**Goal.** Turn a change log into a type 2 dimension.

```sql scaffold
-- Exercise: build a history table
--
-- Goal: one row for every version of every listing.
--
-- app.listing_changes has one row each time a listing got a new room type or
-- price, starting with the day it was created.
--
-- Task:
--   Create the table dim_listing_history with the columns
--     listing_key         1, 2, 3, ... in the order of listing_id, valid_from
--     listing_id
--     title, city_name, region     from app.listings and app.cities
--     room_type
--     nightly_price_vnd
--     valid_from          the day this version started
--     valid_to            the day the next version started,
--                         or DATE '9999-12-31' for the latest version
--     is_current          true for the latest version
--
-- Tip: lead(x, 1, y) OVER (...) returns y when there is no next row.
--
-- Check it: press v. Expect 40 rows, 24 of them current.

-- one row per listing and version
CREATE OR REPLACE TABLE dim_listing_history AS
SELECT c.listing_id,
       l.title,
       ci.city_name,
       ci.region,
       c.room_type,
       c.nightly_price_vnd,
       c.changed_on AS valid_from
FROM app.listing_changes c
JOIN app.listings l ON l.id = c.listing_id
JOIN app.cities ci  ON ci.id = l.city_id;
-- TODO: add listing_key, valid_to and is_current
```

```sql solution
-- one row per listing and version
CREATE OR REPLACE TABLE dim_listing_history AS
WITH versions AS (
  SELECT listing_id,
         room_type,
         nightly_price_vnd,
         changed_on AS valid_from,
         lead(changed_on, 1, DATE '9999-12-31')
           OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
  FROM app.listing_changes
)
SELECT row_number() OVER (ORDER BY v.listing_id, v.valid_from) AS listing_key,
       v.listing_id,
       l.title,
       c.city_name,
       c.region,
       v.room_type,
       v.nightly_price_vnd,
       v.valid_from,
       v.valid_to,
       v.valid_to = DATE '9999-12-31' AS is_current
FROM versions v
JOIN app.listings l ON l.id = v.listing_id
JOIN app.cities c   ON c.id = l.city_id;
```

```sql wrong ends each version one day early, which leaves gaps
CREATE OR REPLACE TABLE dim_listing_history AS
SELECT row_number() OVER (ORDER BY c.listing_id, changed_on) AS listing_key, c.listing_id, l.title, ci.city_name, ci.region, c.room_type, c.nightly_price_vnd,
  changed_on AS valid_from, coalesce(lead(changed_on) OVER w - 1, DATE '9999-12-31') AS valid_to, lead(changed_on) OVER w IS NULL AS is_current
FROM app.listing_changes c JOIN app.listings l ON l.id = c.listing_id JOIN app.cities ci ON ci.id = l.city_id
WINDOW w AS (PARTITION BY c.listing_id ORDER BY changed_on);
```

```sql wrong leaves valid_to NULL for current versions
CREATE OR REPLACE TABLE dim_listing_history AS
SELECT row_number() OVER (ORDER BY c.listing_id, changed_on) AS listing_key, c.listing_id, l.title, ci.city_name, ci.region, c.room_type, c.nightly_price_vnd,
  changed_on AS valid_from, lead(changed_on) OVER w AS valid_to, lead(changed_on) OVER w IS NULL AS is_current
FROM app.listing_changes c JOIN app.listings l ON l.id = c.listing_id JOIN app.cities ci ON ci.id = l.city_id
WINDOW w AS (PARTITION BY c.listing_id ORDER BY changed_on);
```

```sql wrong numbers the keys by start day first
-- one row per listing and version
CREATE OR REPLACE TABLE dim_listing_history AS
WITH versions AS (
  SELECT listing_id,
         room_type,
         nightly_price_vnd,
         changed_on AS valid_from,
         lead(changed_on, 1, DATE '9999-12-31')
           OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
  FROM app.listing_changes
)
SELECT row_number() OVER (ORDER BY v.valid_from, v.listing_id) AS listing_key,
       v.listing_id,
       l.title,
       c.city_name,
       c.region,
       v.room_type,
       v.nightly_price_vnd,
       v.valid_from,
       v.valid_to,
       v.valid_to = DATE '9999-12-31' AS is_current
FROM versions v
JOIN app.listings l ON l.id = v.listing_id
JOIN app.cities c   ON c.id = l.city_id;
```

**Verifier.** `columns`, `unique` on `listing_key`, `unique` on `listing_id, valid_from`, three `no_rows` rules (no NULL in `valid_to`; exactly one current version per listing; each `valid_to` is the next `valid_from`), `matches` on every column except the key, then `matches` on the key, because the task fixes its order. The scaffold fails: three columns are missing.

**Hints.**
1. The end of a version is the start of the next version of the same listing. Which window function looks at the next row?
2. `lead(changed_on, 1, DATE '9999-12-31') OVER (PARTITION BY listing_id ORDER BY changed_on)` is `valid_to`. The key is `row_number() OVER (ORDER BY listing_id, changed_on)`.
3. Compute `valid_to` in a CTE called `versions`. Then select from it with `row_number() OVER (ORDER BY v.listing_id, v.valid_from) AS listing_key` and `v.valid_to = DATE '9999-12-31' AS is_current`, joined to `app.listings` and `app.cities`.

### `open_ended` (exercise) A history table with NULL ends

**Goal.** Query a history table that uses NULL for "still valid".

```sql scaffold
-- Exercise: a history table with NULL ends
--
-- Goal: another team's history table uses NULL as valid_to for the current
-- version. Read the prices of one day from it.
--
-- Task:
--   Create the table prices_on_2020_03_01 with one row per listing: the
--   version that was valid on 2020-03-01, with the columns
--     listing_id
--     room_type
--     nightly_price_vnd
--   Read from listing_history_nulls, which is created below. Leave that
--   statement as it is. A version is valid from valid_from up to, but not
--   including, valid_to.
--
-- Check it: press v. Expect 24 rows. Listing 5 changed on exactly that day.

CREATE OR REPLACE TABLE listing_history_nulls AS
SELECT listing_id, room_type, nightly_price_vnd,
       changed_on AS valid_from,
       lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
FROM app.listing_changes;

CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT listing_id, room_type, nightly_price_vnd
FROM listing_history_nulls
WHERE DATE '2020-03-01' BETWEEN valid_from AND valid_to;
-- TODO: most listings are missing, and one shows the wrong version
```

```sql solution
CREATE OR REPLACE TABLE listing_history_nulls AS
SELECT listing_id, room_type, nightly_price_vnd,
       changed_on AS valid_from,
       lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to
FROM app.listing_changes;

CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT listing_id, room_type, nightly_price_vnd
FROM listing_history_nulls
WHERE valid_from <= DATE '2020-03-01'
  AND (valid_to > DATE '2020-03-01' OR valid_to IS NULL);
```

```sql wrong keeps BETWEEN, so listing 5 appears twice
CREATE OR REPLACE TABLE listing_history_nulls AS
SELECT listing_id, room_type, nightly_price_vnd, changed_on AS valid_from, lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS valid_to FROM app.listing_changes;
CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT listing_id, room_type, nightly_price_vnd FROM listing_history_nulls
WHERE DATE '2020-03-01' BETWEEN valid_from AND coalesce(valid_to, DATE '9999-12-31');
```

```sql wrong takes only current versions
CREATE OR REPLACE TABLE prices_on_2020_03_01 AS
SELECT id AS listing_id, room_type, nightly_price_vnd FROM app.listings;
```

**Verifier.** `columns`, `unique` on `listing_id`, a `no_rows` rule for listings that are missing, `matches` on all rows. The scaffold runs, but `d <= NULL` is not true, so it returns only listings that changed again later.

**Hints.**
1. Run the scaffold and look at which listings come back. What do the missing ones have in `valid_to`?
2. Split `BETWEEN` into two tests: `valid_from` on or before the day, and the day earlier than `valid_to`. The second one must also accept `valid_to IS NULL`.
3. `WHERE valid_from <= DATE '2020-03-01' AND (valid_to > DATE '2020-03-01' OR valid_to IS NULL)`. Mind the brackets around the OR.

### Quiz topics (Stage 5)

1. Type 1 or type 2, for a corrected typo.
2. Type 1 or type 2, for a real change that reports must keep.
3. What happens to old bookings in reports after a type 1 change.
4. Why a type 2 dimension needs a key of its own.
5. Reading `valid_from` and `valid_to`: which version is valid on the day of the change.
6. Why `BETWEEN` returns two versions on a change day.
7. What `valid_to > d` gives when `valid_to` is NULL.
8. What `lead` returns for the last version, with and without a default.

## Stage 6 — Using and loading history

### `as_of_joins` (lesson) Join a fact to the right version

**Goal.** Look up the version that was valid when the event happened, and choose between "as it was" and "as it is now".

**Outline.**
1. *The lookup.* Join on the natural key **and** the date: `d.listing_id = b.listing_id AND b.created_at::DATE >= d.valid_from AND b.created_at::DATE < d.valid_to`.
2. *Store the key once.* Do this while loading the fact. Reports then join on `listing_key` alone and always get the right version.
3. *Which date?* The date of the event the fact records. Here the booking day, because the price was agreed then.
4. *Prove it.* For every booking, `nights * nightly_price_vnd` of the version it points at must equal `amount_vnd`.
5. *Two honest questions.* "Revenue by room type **as booked**" joins on `listing_key`. "Revenue by **today's** room type" goes from the version to the current row through `listing_id`.
6. *Say which one you used.* Put it in the column name or the title.

**Diagram.** The listing 8 timeline from the last lesson with three bookings dropped on it as dots, each with an arrow to the version it falls in. One dot sits exactly on 2020-02-01 and points at the new version.

**Worked example.** Booking 43 (listing 8, 2020-01-04): 5 nights at 600,000 is 3,000,000. The current price, 900,000, would give 4,500,000.

### `point_in_time` (exercise) Look up the version at booking time

**Goal.** Load the fact with the key of the version that was valid on the booking day.

```sql scaffold
-- Exercise: look up the version at booking time
--
-- Goal: fct_bookings points at the version of the listing that the guest saw.
--
-- dim_guest, dim_date and dim_listing_history exist already.
--
-- Task:
--   Create the table fct_bookings with one row per booking and the columns
--     booking_id
--     guest_key           -1 when unknown
--     listing_key         the version valid on the day of created_at
--     booked_date_key, check_in_date_key
--     platform, state, nights, amount_vnd
--
-- Check it: press v. Expect 400 rows. The check multiplies nights by the
-- price of the version you picked, and compares it with amount_vnd.

-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
       strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
       b.platform,
       b.state,
       b.nights,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id
JOIN dim_listing_history h ON h.listing_id = b.listing_id;
-- TODO: a booking must match one version, not all of them
```

```sql solution
-- one row per booking
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
       strftime(b.check_in, '%Y%m%d')::INTEGER   AS check_in_date_key,
       b.platform,
       b.state,
       b.nights,
       b.amount_vnd
FROM app.bookings b
LEFT JOIN dim_guest g ON g.guest_id = b.user_id
JOIN dim_listing_history h
  ON  h.listing_id = b.listing_id
  AND b.created_at::DATE >= h.valid_from
  AND b.created_at::DATE <  h.valid_to;
```

```sql wrong BETWEEN matches two versions on a change day
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id, coalesce(g.guest_key, -1) AS guest_key, h.listing_key, strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
  strftime(b.check_in, '%Y%m%d')::INTEGER AS check_in_date_key, b.platform, b.state, b.nights, b.amount_vnd
FROM app.bookings b LEFT JOIN dim_guest g ON g.guest_id = b.user_id
JOIN dim_listing_history h ON h.listing_id = b.listing_id AND b.created_at::DATE BETWEEN h.valid_from AND h.valid_to;
```

```sql wrong always takes the current version
CREATE OR REPLACE TABLE fct_bookings AS
SELECT b.id AS booking_id, coalesce(g.guest_key, -1) AS guest_key, h.listing_key, strftime(b.created_at, '%Y%m%d')::INTEGER AS booked_date_key,
  strftime(b.check_in, '%Y%m%d')::INTEGER AS check_in_date_key, b.platform, b.state, b.nights, b.amount_vnd
FROM app.bookings b LEFT JOIN dim_guest g ON g.guest_id = b.user_id JOIN dim_listing_history h ON h.listing_id = b.listing_id AND h.is_current;
```

**Verifier.** `columns`, `unique` on `booking_id`, `relationship` for `guest_key`, `listing_key` and both date keys, `matches` on the row count and total, a `no_rows` rule that `nights * nightly_price_vnd = amount_vnd` through `listing_key`, `matches` on booking, `listing_id`, `valid_from` and `guest_id` read through the dimensions, `matches` on the other columns. The scaffold fails `unique`: a booking of a listing with three versions appears three times. 16 bookings fall exactly on a change day, so `BETWEEN` is caught.

**Hints.**
1. Matching on `listing_id` finds all versions. You need one more fact to pick one: the day of the booking.
2. Add two conditions to the join: the booking day is on or after `valid_from`, and before `valid_to`. Do not use `BETWEEN`.
3. `JOIN dim_listing_history h ON h.listing_id = b.listing_id AND b.created_at::DATE >= h.valid_from AND b.created_at::DATE < h.valid_to`.

### `as_was_as_is` (exercise) As it was, as it is

**Goal.** Report the same money by the old and by the current value of an attribute.

```sql scaffold
-- Exercise: as it was, as it is
--
-- Goal: revenue by room type, in two versions: the room type at the time of
-- booking, and the room type the listing has today.
--
-- fct_bookings (with listing_key) and dim_listing_history exist already.
--
-- Task:
--   Create the table room_type_revenue for bookings with state 'checked_out',
--   with the columns
--     room_type_when_booked
--     room_type_now
--     revenue_vnd
--   and one row per combination that occurs.
--
-- Check it: press v. The rows add up to 993,750,000.

CREATE OR REPLACE TABLE room_type_revenue AS
SELECT h.room_type       AS room_type_when_booked,
       h.room_type       AS room_type_now,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
WHERE f.state = 'checked_out'
GROUP BY ALL;
-- TODO: room_type_now must come from the current version of the same listing
```

```sql solution
CREATE OR REPLACE TABLE room_type_revenue AS
SELECT booked.room_type  AS room_type_when_booked,
       now.room_type     AS room_type_now,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history AS booked ON booked.listing_key = f.listing_key
JOIN dim_listing_history AS now    ON now.listing_id = booked.listing_id AND now.is_current
WHERE f.state = 'checked_out'
GROUP BY booked.room_type, now.room_type;
```

```sql wrong forgets is_current, so money is counted once per version
CREATE OR REPLACE TABLE room_type_revenue AS
SELECT booked.room_type AS room_type_when_booked, n.room_type AS room_type_now, sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f JOIN dim_listing_history booked USING (listing_key) JOIN dim_listing_history n ON n.listing_id = booked.listing_id
WHERE f.state = 'checked_out' GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on the two room type columns, `matches` on the total, `matches` on all rows. The scaffold runs, and its total is right, but it has only the rows where both columns are equal.

**Hints.**
1. You need two copies of `dim_listing_history`: the version the fact points at, and the current version of the same listing.
2. Join the first copy on `listing_key`. Join the second copy on `listing_id`, and keep only `is_current` rows there.
3. `JOIN dim_listing_history AS booked ON booked.listing_key = f.listing_key JOIN dim_listing_history AS now ON now.listing_id = booked.listing_id AND now.is_current`.

### `loading_history` (lesson) Load new versions every day

**Goal.** Add a day of changes to a history table with two statements that are safe to run twice.

**Outline.**
1. *Why not rebuild.* Most sources overwrite. If you only have today's export, the past exists nowhere but in your table.
2. *Step 1, close.* For each current row whose values differ from the export, set `valid_to` to the load day and `is_current` to false.
3. *Step 2, insert.* Add a row for each listing in the export that has no current row. That covers both changed listings (just closed) and new ones.
4. *Compare safely.* `a IS DISTINCT FROM b` treats NULL as a value. `a <> b` gives NULL when either side is NULL.
5. *New keys.* `(SELECT max(listing_key) FROM ...) + row_number() OVER (...)`. Never renumber old rows, because facts point at them.
6. *Safe to run twice.* After the first run, nothing differs and every listing has a current row, so both steps do nothing. This is called **idempotent**.
7. *Why not one simple MERGE.* A changed listing needs an update and an insert, and in a `MERGE` each matched pair of rows gets only the first `WHEN` clause that applies. Two steps are easier to read and to check.
8. *Check your history.* No overlaps, no gaps, one current row per listing.

**Diagram.** Listing 3 before the load, after step 1 (closed at 2020-07-01) and after step 2 (a new open row). A side note: "run it again: nothing changes".

**Worked example.** Listing 3 in the export of 2020-07-01: 1,150,000 becomes 1,250,000. Show its rows after each step.

### `scd2_load` (exercise) Load one day of changes

**Goal.** Write an incremental type 2 load that is safe to run twice.

```sql scaffold
-- Exercise: load one day of changes
--
-- Goal: it is 2020-07-01. Bring the new export into dim_listing_history and
-- keep the history.
--
-- dim_listing_history (40 rows) exists already.
--
-- Task:
--   1. Close: for current rows whose room_type or nightly_price_vnd differs
--      from incoming, set valid_to = DATE '2020-07-01' and is_current = false.
--   2. Insert: for each listing in incoming that has no current row, add one with
--        listing_key   higher than every existing key, no duplicates
--        valid_from    DATE '2020-07-01'
--        valid_to      DATE '9999-12-31'
--        is_current    true
--   Do not touch other rows. Listing 24 is no longer in the export: leave its
--   row as it is. The check runs your file twice.
--
-- Check it: press v. Expect 44 rows: 3 changed listings and 1 new one.

-- the export of 2020-07-01, with the names used in dim_listing_history
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd
FROM app.listings_20200701 l
JOIN app.cities c ON c.id = l.city_id;

-- TODO 1: UPDATE dim_listing_history ...

-- TODO 2: INSERT INTO dim_listing_history ...
```

```sql solution
CREATE OR REPLACE VIEW incoming AS
SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd
FROM app.listings_20200701 l
JOIN app.cities c ON c.id = l.city_id;

UPDATE dim_listing_history AS h
SET valid_to = DATE '2020-07-01', is_current = false
FROM incoming i
WHERE i.listing_id = h.listing_id
  AND h.is_current
  AND (i.room_type IS DISTINCT FROM h.room_type
       OR i.nightly_price_vnd IS DISTINCT FROM h.nightly_price_vnd);

INSERT INTO dim_listing_history
  (listing_key, listing_id, title, city_name, region, room_type, nightly_price_vnd, valid_from, valid_to, is_current)
SELECT (SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (ORDER BY i.listing_id),
       i.listing_id, i.title, i.city_name, i.region, i.room_type, i.nightly_price_vnd,
       DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i
WHERE NOT EXISTS (
  SELECT 1 FROM dim_listing_history h
  WHERE h.listing_id = i.listing_id AND h.is_current
);
```

```sql wrong gives every listing a new version, also unchanged ones
CREATE OR REPLACE VIEW incoming AS SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id;
UPDATE dim_listing_history SET valid_to = DATE '2020-07-01', is_current = false WHERE is_current;
INSERT INTO dim_listing_history SELECT (SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (), listing_id, title, city_name, region, room_type, nightly_price_vnd, DATE '2020-07-01', DATE '9999-12-31', true FROM incoming;
```

```sql wrong inserts changed rows but never closes the old ones
CREATE OR REPLACE VIEW incoming AS SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id;
INSERT INTO dim_listing_history SELECT (SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (), listing_id, title, city_name, region, room_type, nightly_price_vnd, DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i WHERE NOT EXISTS (SELECT 1 FROM dim_listing_history h WHERE h.listing_id = i.listing_id AND h.is_current AND h.room_type = i.room_type AND h.nightly_price_vnd = i.nightly_price_vnd);
```

```sql wrong forgets the new listing
CREATE OR REPLACE VIEW incoming AS SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id WHERE l.id <= 24;
UPDATE dim_listing_history AS h SET valid_to = DATE '2020-07-01', is_current = false FROM incoming i WHERE i.listing_id = h.listing_id AND h.is_current AND (i.room_type <> h.room_type OR i.nightly_price_vnd <> h.nightly_price_vnd);
INSERT INTO dim_listing_history SELECT (SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (), listing_id, title, city_name, region, room_type, nightly_price_vnd, DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i WHERE NOT EXISTS (SELECT 1 FROM dim_listing_history h WHERE h.listing_id = i.listing_id AND h.is_current);
```

```sql wrong gives the new rows keys below the old ones
CREATE OR REPLACE VIEW incoming AS SELECT l.id AS listing_id, l.title, c.city_name, c.region, l.room_type, l.nightly_price_vnd FROM app.listings_20200701 l JOIN app.cities c ON c.id = l.city_id;
UPDATE dim_listing_history AS h SET valid_to = DATE '2020-07-01', is_current = false FROM incoming i WHERE i.listing_id = h.listing_id AND h.is_current AND (i.room_type <> h.room_type OR i.nightly_price_vnd <> h.nightly_price_vnd);
INSERT INTO dim_listing_history SELECT 1 - row_number() OVER (), listing_id, title, city_name, region, room_type, nightly_price_vnd, DATE '2020-07-01', DATE '9999-12-31', true
FROM incoming i WHERE NOT EXISTS (SELECT 1 FROM dim_listing_history h WHERE h.listing_id = i.listing_id AND h.is_current);
```

**Verifier.** Setup builds `dim_listing_history`. Rules: `unique` on `listing_key`; `no_rows` for listings with a number of current rows other than one; `matches` on the old versions with their keys (`valid_from` before 2020-07-01), which proves nothing was renumbered; `matches` on all columns except the key; `no_rows` for new keys that are not above the old ones; `rerun`; then `unique` and `matches` again. The scaffold runs (it creates the view) and fails: 0 of 4 new rows.

**Hints.**
1. Do the closing first. After it, "listings with no current row" is exactly the list you must insert: the three you closed, and the new one.
2. The update joins `incoming` to current rows and tests both columns with `IS DISTINCT FROM`. The insert uses `NOT EXISTS (... h.listing_id = i.listing_id AND h.is_current)`. Keys start at `(SELECT max(listing_key) FROM dim_listing_history)`.
3. `UPDATE dim_listing_history AS h SET valid_to = DATE '2020-07-01', is_current = false FROM incoming i WHERE i.listing_id = h.listing_id AND h.is_current AND (i.room_type IS DISTINCT FROM h.room_type OR i.nightly_price_vnd IS DISTINCT FROM h.nightly_price_vnd);` Then insert `(SELECT max(listing_key) FROM dim_listing_history) + row_number() OVER (ORDER BY i.listing_id)` and the other nine columns from `incoming i` where no current row exists.

### `scd2_audit` (exercise) Find what is wrong in a history table

**Goal.** Test a history table for overlaps, gaps and extra current rows.

```sql scaffold
-- Exercise: find what is wrong in a history table
--
-- Goal: a history table was loaded by a script with bugs. List every problem.
--
-- Task:
--   Create the table history_problems with the columns
--     listing_id
--     problem      'overlap'      the next version starts before this one ends
--                  'gap'          the next version starts after this one ends
--                  'two current'  the listing has more than one current row
--   and one row per listing and problem.
--   A listing can have more than one problem.
--
-- Check it: press v. Expect 4 rows.

CREATE OR REPLACE TABLE bad_history AS
SELECT * FROM (VALUES
  (1, DATE '2020-01-01', DATE '9999-12-31', true),
  (2, DATE '2020-01-01', DATE '2020-02-10', false),
  (2, DATE '2020-02-10', DATE '9999-12-31', true),
  (3, DATE '2020-01-01', DATE '2020-02-10', false),
  (3, DATE '2020-02-05', DATE '9999-12-31', true),
  (4, DATE '2020-01-01', DATE '2020-03-01', false),
  (4, DATE '2020-03-15', DATE '9999-12-31', true),
  (5, DATE '2020-01-01', DATE '9999-12-31', true),
  (5, DATE '2020-04-01', DATE '9999-12-31', true),
  (6, DATE '2020-01-01', DATE '2020-02-01', false),
  (6, DATE '2020-02-01', DATE '2020-05-01', false),
  (6, DATE '2020-05-01', DATE '9999-12-31', true)
) AS t (listing_id, valid_from, valid_to, is_current);

CREATE OR REPLACE TABLE history_problems AS
WITH ordered AS (
  SELECT listing_id, valid_from, valid_to, is_current,
         lead(valid_from) OVER (PARTITION BY listing_id ORDER BY valid_from) AS next_from
  FROM bad_history
)
SELECT DISTINCT listing_id, 'overlap' AS problem
FROM ordered
WHERE next_from < valid_to;
-- TODO: add 'gap' and 'two current' with UNION ALL
```

```sql solution
CREATE OR REPLACE TABLE bad_history AS
SELECT * FROM (VALUES
  (1, DATE '2020-01-01', DATE '9999-12-31', true),
  (2, DATE '2020-01-01', DATE '2020-02-10', false),
  (2, DATE '2020-02-10', DATE '9999-12-31', true),
  (3, DATE '2020-01-01', DATE '2020-02-10', false),
  (3, DATE '2020-02-05', DATE '9999-12-31', true),
  (4, DATE '2020-01-01', DATE '2020-03-01', false),
  (4, DATE '2020-03-15', DATE '9999-12-31', true),
  (5, DATE '2020-01-01', DATE '9999-12-31', true),
  (5, DATE '2020-04-01', DATE '9999-12-31', true),
  (6, DATE '2020-01-01', DATE '2020-02-01', false),
  (6, DATE '2020-02-01', DATE '2020-05-01', false),
  (6, DATE '2020-05-01', DATE '9999-12-31', true)
) AS t (listing_id, valid_from, valid_to, is_current);

CREATE OR REPLACE TABLE history_problems AS
WITH ordered AS (
  SELECT listing_id, valid_from, valid_to, is_current,
         lead(valid_from) OVER (PARTITION BY listing_id ORDER BY valid_from) AS next_from
  FROM bad_history
)
SELECT DISTINCT listing_id, 'overlap' AS problem
FROM ordered
WHERE next_from < valid_to
UNION ALL
SELECT DISTINCT listing_id, 'gap'
FROM ordered
WHERE next_from > valid_to
UNION ALL
SELECT listing_id, 'two current'
FROM bad_history
WHERE is_current
GROUP BY listing_id
HAVING count(*) > 1;
```

```sql wrong treats a clean handover as a gap
CREATE OR REPLACE TABLE history_problems AS
WITH ordered AS (SELECT *, lead(changed_on) OVER (PARTITION BY listing_id ORDER BY changed_on) AS next_from FROM app.listing_changes)
SELECT DISTINCT listing_id, 'gap' AS problem FROM ordered WHERE next_from IS NOT NULL;
```

**Verifier.** `columns`, `unique` on `listing_id, problem`, one `matches` rule per problem type (with `hide`), and a `no_rows` rule that no other problem name is used. The expected rows are 3 overlap, 5 overlap, 4 gap, 5 two current. The scaffold passes the overlap rule and fails the other two.

**Hints.**
1. The scaffold already gives you each version's end and the start of the next one. A gap is the same comparison the other way round.
2. A gap is `next_from > valid_to`. For the third problem, count the current rows of each listing with `GROUP BY` and `HAVING`.
3. Add `UNION ALL SELECT DISTINCT listing_id, 'gap' FROM ordered WHERE next_from > valid_to UNION ALL SELECT listing_id, 'two current' FROM bad_history WHERE is_current GROUP BY listing_id HAVING count(*) > 1`.

### Quiz topics (Stage 6)

1. The two parts of a point-in-time join condition.
2. Which date to use for the lookup.
3. Which version a booking on the change day belongs to.
4. "As booked" or "as it is now", for a sample question.
5. The order of steps in a type 2 load, and why closing comes first.
6. `IS DISTINCT FROM` against `<>` when a value is NULL.
7. What idempotent means, by example.
8. Why old surrogate keys must never be renumbered.

## Stage 7 — Three kinds of fact table

### `snapshots` (lesson) Transactions and periodic snapshots

**Goal.** Tell a transaction fact from a periodic snapshot, and handle numbers that must not be summed over time.

**Outline.**
1. *Transaction fact.* One row per event, written once. `fct_bookings` and `app.payments`. Good for "how many" and "how much".
2. *Some questions are about a level, not an event.* "How full was the listing in March?" "How many reviews did it have at the end of March?"
3. *Periodic snapshot.* One row per thing per period, **also when nothing happened**. A listing with no nights in March has a row with 0.
4. *Build it dense.* `CROSS JOIN` the months with the listings to get every pair, then `LEFT JOIN` the numbers.
5. *Semi-additive.* A level such as `reviews_to_date` can be summed over listings but not over months: January's reviews are still inside February's number. Over time, take the last value of the period.
6. *Side by side.* `nights_booked` is additive; `reviews_to_date` is semi-additive.

**Diagram.** A grid with listings down and months across. Each cell holds nights and reviews to date. One cell shows 0. Under the grid: nights summed across is ticked, reviews summed across is crossed out.

**Worked example.** Listing 8 for January to March 2020: nights per month and reviews to date per month, read from the solution table.

### `fct_listing_month` (exercise) Build a monthly snapshot

**Goal.** Build a dense periodic snapshot with one row per listing and month.

```sql scaffold
-- Exercise: build a monthly snapshot
--
-- Goal: how full was each listing in each month, and how many reviews did it
-- have by the end of the month?
--
-- dim_listing, dim_date and booking_nights (one row per booked night, from
-- Stage 1) exist already.
--
-- Task:
--   Create the table fct_listing_month with one row per listing and month,
--   for all 24 listings and the months January to June 2020, with the columns
--     month_start       DATE, such as 2020-03-01
--     listing_id
--     nights_booked     rows of booking_nights in that month (0 when none)
--     reviews_to_date   reviews of this listing written before the next month
--                       starts, from all earlier months too (0 when none)
--
-- Tip: app.reviews has a booking_id. app.bookings turns it into a listing_id.
--
-- Check it: press v. Expect 144 rows (24 x 6).

-- one row per listing and month
CREATE OR REPLACE TABLE fct_listing_month AS
SELECT date_trunc('month', night)::DATE AS month_start,
       listing_id,
       count(*) AS nights_booked
FROM booking_nights
WHERE night >= DATE '2020-01-01' AND night < DATE '2020-07-01'
GROUP BY ALL;
-- TODO: months without a booking are missing, and so is reviews_to_date
```

```sql solution
-- one row per listing and month
CREATE OR REPLACE TABLE fct_listing_month AS
WITH months AS (
  SELECT full_date AS month_start, (full_date + INTERVAL 1 MONTH)::DATE AS next_month
  FROM dim_date
  WHERE year = 2020 AND month <= 6 AND day(full_date) = 1
), nights AS (
  SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS nights_booked
  FROM booking_nights
  GROUP BY ALL
), reviews AS (
  SELECT b.listing_id, r.created_at
  FROM app.reviews r
  JOIN app.bookings b ON b.id = r.booking_id
)
SELECT m.month_start,
       l.listing_id,
       coalesce(n.nights_booked, 0) AS nights_booked,
       (SELECT count(*) FROM reviews r
        WHERE r.listing_id = l.listing_id AND r.created_at < m.next_month) AS reviews_to_date
FROM months m
CROSS JOIN dim_listing l
LEFT JOIN nights n ON n.month_start = m.month_start AND n.listing_id = l.listing_id;
```

```sql wrong counts only the reviews of that month
CREATE OR REPLACE TABLE fct_listing_month AS
WITH months AS (SELECT full_date AS month_start FROM dim_date WHERE year = 2020 AND month <= 6 AND day(full_date) = 1),
n AS (SELECT date_trunc('month', night)::DATE AS month_start, listing_id, count(*) AS c FROM booking_nights GROUP BY ALL),
r AS (SELECT date_trunc('month', r.created_at)::DATE AS month_start, listing_id, count(*) AS c FROM app.reviews r JOIN app.bookings b ON b.id = r.booking_id GROUP BY ALL)
SELECT m.month_start, l.listing_id, coalesce(n.c, 0) AS nights_booked, coalesce(r.c, 0) AS reviews_to_date
FROM months m CROSS JOIN dim_listing l LEFT JOIN n USING (month_start, listing_id) LEFT JOIN r USING (month_start, listing_id);
```

**Verifier.** Setup builds `booking_nights`, `dim_listing`, `dim_date`. Rules: `columns`, `unique` on `month_start, listing_id`, a `no_rows` rule for missing pairs of listing and month, `matches` on nights, `matches` on reviews. The scaffold fails: `reviews_to_date` is missing and 32 pairs have no row.

**Hints.**
1. First make the 144 rows with nothing in them: every month with every listing. Then attach the numbers.
2. `CROSS JOIN` six month rows with `dim_listing`. `LEFT JOIN` your nights per month. For reviews, count everything written before the next month starts, not only this month's.
3. Months: `SELECT full_date AS month_start FROM dim_date WHERE year = 2020 AND month <= 6 AND day(full_date) = 1`. Reviews: `(SELECT count(*) FROM app.reviews r JOIN app.bookings b ON b.id = r.booking_id WHERE b.listing_id = l.listing_id AND r.created_at < m.month_start + INTERVAL 1 MONTH)`.

### `semi_additive` (exercise) Sum over listings, not over months

**Goal.** Report an additive and a semi-additive measure for a longer period.

```sql scaffold
-- Exercise: sum over listings, not over months
--
-- Goal: one line per quarter, from the monthly snapshot.
--
-- fct_listing_month and dim_date exist already.
--
-- Task:
--   Create the table quarter_report with one row per quarter of 2020 (1 and 2)
--   and the columns
--     quarter
--     nights_booked     all nights booked in the quarter
--     reviews_to_date   reviews of all listings at the end of the quarter
--
-- Check it: press v. The last quarter must show 181 reviews: that is all
-- the reviews in app.reviews.

CREATE OR REPLACE TABLE quarter_report AS
SELECT quarter(month_start) AS quarter,
       sum(nights_booked)   AS nights_booked,
       sum(reviews_to_date) AS reviews_to_date
FROM fct_listing_month
GROUP BY quarter(month_start);
-- TODO: January's reviews are counted again in February and in March
```

```sql solution
CREATE OR REPLACE TABLE quarter_report AS
SELECT quarter(month_start) AS quarter,
       sum(nights_booked)   AS nights_booked,
       sum(reviews_to_date) FILTER (WHERE month(month_start) IN (3, 6)) AS reviews_to_date
FROM fct_listing_month
GROUP BY quarter(month_start);
```

```sql wrong takes the largest single listing
CREATE OR REPLACE TABLE quarter_report AS
SELECT quarter(month_start) AS quarter, sum(nights_booked) AS nights_booked, max(reviews_to_date) AS reviews_to_date
FROM fct_listing_month GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `quarter`, `matches` on nights, `matches` on reviews. The scaffold passes nights and fails reviews.

**Hints.**
1. Over listings you may add `reviews_to_date`. Over months you want only one month. Which one?
2. The last month of quarter 1 is March and of quarter 2 is June. `sum(...) FILTER (WHERE ...)` sums only some rows and leaves the nights alone.
3. `sum(reviews_to_date) FILTER (WHERE month(month_start) IN (3, 6)) AS reviews_to_date`.

### `accumulating_snapshots` (lesson) Accumulating snapshots

**Goal.** Follow one thing through its steps in one row that fills up over time.

**Outline.**
1. *A process with steps.* Booked, confirmed, checked in, checked out. Questions are about time between steps and about how many get through.
2. *Accumulating snapshot.* One row per booking, one date column per milestone. A step that has not happened is NULL. When it happens, the row is **updated**. The other two kinds of fact are only added to.
3. *From events to columns.* `min(happened_at) FILTER (WHERE event = 'confirmed')`, grouped by booking.
4. *Why `min`.* The app saved "confirmed" twice for 9 bookings. The first one is when it happened.
5. *Lags as measures.* `date_diff('day', booked_on, confirmed_on)`: NULL when the step has not happened, yet or ever. `avg` skips NULLs, so an average covers finished steps only.
6. *Summary table.* The three kinds of fact table: what one row is, whether rows are updated, a typical question.

**Diagram.** One booking row drawn three times, on three days, with the milestone cells filling in from left to right. Beside it, a cancelled booking: `cancelled_on` is filled, the three middle cells stay empty.

**Worked example.** Booking 44: its events from `app.booking_events`, then its one row in the snapshot.

### `fct_booking_lifecycle` (exercise) Build an accumulating snapshot

**Goal.** Pivot events into one row per booking with a date per milestone.

```sql scaffold
-- Exercise: build an accumulating snapshot
--
-- Goal: one row per booking, with the day of each step.
--
-- app.booking_events has one row per event: booked, confirmed, checked_in,
-- checked_out or cancelled. Some events were saved twice; the first one counts.
--
-- Task:
--   Create the table fct_booking_lifecycle with one row per booking and the columns
--     booking_id
--     booked_on, confirmed_on, checked_in_on, checked_out_on, cancelled_on
--                       DATE, or NULL when the step has not happened
--     days_to_confirm   whole days from booked_on to confirmed_on, or NULL
--
-- Tip: date_diff('day', a, b) counts the days from a to b.
--
-- Check it: press v. Expect 400 rows.

-- one row per booking
CREATE OR REPLACE TABLE fct_booking_lifecycle AS
SELECT b.booking_id,
       b.happened_at::DATE AS booked_on,
       c.happened_at::DATE AS confirmed_on
FROM app.booking_events b
JOIN app.booking_events c ON c.booking_id = b.booking_id AND c.event = 'confirmed'
WHERE b.event = 'booked';
-- TODO: unconfirmed bookings are gone, some appear twice, and columns are missing
```

```sql solution
-- one row per booking
CREATE OR REPLACE TABLE fct_booking_lifecycle AS
WITH steps AS (
  SELECT booking_id,
         min(happened_at) FILTER (WHERE event = 'booked')::DATE      AS booked_on,
         min(happened_at) FILTER (WHERE event = 'confirmed')::DATE   AS confirmed_on,
         min(happened_at) FILTER (WHERE event = 'checked_in')::DATE  AS checked_in_on,
         min(happened_at) FILTER (WHERE event = 'checked_out')::DATE AS checked_out_on,
         min(happened_at) FILTER (WHERE event = 'cancelled')::DATE   AS cancelled_on
  FROM app.booking_events
  GROUP BY booking_id
)
SELECT *, date_diff('day', booked_on, confirmed_on) AS days_to_confirm
FROM steps;
```

```sql wrong takes the last confirmation instead of the first
CREATE OR REPLACE TABLE fct_booking_lifecycle AS
WITH s AS (SELECT booking_id, max(happened_at) FILTER (WHERE event = 'booked')::DATE AS booked_on, max(happened_at) FILTER (WHERE event = 'confirmed')::DATE AS confirmed_on,
  max(happened_at) FILTER (WHERE event = 'checked_in')::DATE AS checked_in_on, max(happened_at) FILTER (WHERE event = 'checked_out')::DATE AS checked_out_on,
  max(happened_at) FILTER (WHERE event = 'cancelled')::DATE AS cancelled_on FROM app.booking_events GROUP BY booking_id)
SELECT *, date_diff('day', booked_on, confirmed_on) AS days_to_confirm FROM s;
```

**Verifier.** `columns`, `unique` on `booking_id`, a `no_rows` rule for bookings that are missing, `matches` on the five dates, `matches` on `days_to_confirm`. The scaffold fails: four columns are missing, 57 bookings have no row and 9 have two.

**Hints.**
1. A self-join per step drops rows or repeats them. One pass with `GROUP BY booking_id` can fill all five columns.
2. An aggregate can look at some rows only: `min(happened_at) FILTER (WHERE event = 'confirmed')`. `min` also solves the double events.
3. Write that line for each of the five events with `::DATE` after the filter, group by `booking_id` in a CTE, and add `date_diff('day', booked_on, confirmed_on) AS days_to_confirm` outside it.

### Quiz topics (Stage 7)

1. Match three questions to the three kinds of fact table.
2. The grain of a periodic snapshot.
3. Why a snapshot has rows for months with nothing.
4. Additive or semi-additive, for nights and for reviews to date.
5. How to report a level for a whole quarter.
6. Which kind of fact table updates existing rows.
7. What NULL means in a milestone column.
8. Why `min` is used on repeated events.

## Stage 8 — Conformed dimensions and bridges

### `conformed_dimensions` (lesson) Conformed dimensions

**Goal.** Compare two business processes safely because they share the same dimensions.

**Outline.**
1. *One dimension, many facts.* Bookings and tickets both point at the same `dim_guest`, `dim_listing_history` and `dim_date`. A dimension shared like this is **conformed**.
2. *What goes wrong without it.* Two teams with their own city lists: "HCMC" and "Ho Chi Minh City" never meet in one report.
3. *The bus matrix.* A table with processes as rows (bookings, payments, tickets, reviews), dimensions as columns, and a mark where they meet. Draw it before building.
4. *Drill across.* Summarize each fact to the same grain, city and month. Then join the results. This is the fix from Stage 4 with a name.
5. *Use a full join.* A city can have tickets in a month without bookings, or the other way round. `FULL JOIN ... USING (...)` keeps both, and `coalesce` turns NULL into 0.
6. *Ratios last.* Divide after the join, with `nullif`.

**Diagram.** The bus matrix, with the columns that bookings and tickets share highlighted.

**Worked example.** Two small results, bookings per city and tickets per city for one month, joined to one.

### `fct_tickets` (exercise) A second fact table

**Goal.** Build a new fact that uses the dimensions you already have.

```sql scaffold
-- Exercise: a second fact table
--
-- Goal: support tickets, connected to the same dimensions as bookings.
--
-- dim_guest, dim_date and dim_listing_history exist already.
--
-- Task:
--   Create the table fct_tickets with one row per ticket and the columns
--     ticket_id         app.tickets.id
--     guest_key         from dim_guest, -1 when unknown
--     listing_key       the version of the listing valid on the day of opened_at
--     opened_date_key   the day of opened_at, such as 20200104
--     topic
--
-- Check it: press v. Expect 70 rows, 2 of them with guest_key -1.

-- one row per ticket
CREATE OR REPLACE TABLE fct_tickets AS
SELECT id         AS ticket_id,
       user_id    AS guest_key,
       listing_id AS listing_key,
       topic
FROM app.tickets;
-- TODO: these are the app's ids, not the keys of your dimensions
```

```sql solution
-- one row per ticket
CREATE OR REPLACE TABLE fct_tickets AS
SELECT t.id AS ticket_id,
       coalesce(g.guest_key, -1) AS guest_key,
       h.listing_key,
       strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key,
       t.topic
FROM app.tickets t
LEFT JOIN dim_guest g ON g.guest_id = t.user_id
JOIN dim_listing_history h
  ON  h.listing_id = t.listing_id
  AND t.opened_at::DATE >= h.valid_from
  AND t.opened_at::DATE <  h.valid_to;
```

```sql wrong uses the current version of the listing
CREATE OR REPLACE TABLE fct_tickets AS
SELECT t.id AS ticket_id, coalesce(g.guest_key, -1) AS guest_key, h.listing_key, strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key, t.topic
FROM app.tickets t LEFT JOIN dim_guest g ON g.guest_id = t.user_id JOIN dim_listing_history h ON h.listing_id = t.listing_id AND h.is_current;
```

```sql wrong drops the tickets of unknown guests
CREATE OR REPLACE TABLE fct_tickets AS
SELECT t.id AS ticket_id, g.guest_key, h.listing_key, strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key, t.topic
FROM app.tickets t JOIN dim_guest g ON g.guest_id = t.user_id JOIN dim_listing_history h ON h.listing_id = t.listing_id AND t.opened_at::DATE >= h.valid_from AND t.opened_at::DATE < h.valid_to;
```

**Verifier.** `columns`, `unique` on `ticket_id`, `relationship` for the three keys, `matches` on ticket, `guest_id`, `listing_id` and `valid_from` read through the dimensions, `matches` on date and topic. The scaffold fails: `opened_date_key` is missing, and its app ids lead to the wrong guests and listings even where they happen to exist as keys.

**Hints.**
1. You have done both lookups before: the guest in Stage 3, the listing version in Stage 6. Only the date column has another name.
2. `LEFT JOIN dim_guest` on `guest_id` with `coalesce(..., -1)`, and join `dim_listing_history` on `listing_id` plus the two date conditions on `opened_at::DATE`.
3. Copy the joins from `point_in_time`, change `b.` to `t.`, `created_at` to `opened_at`, and select `strftime(t.opened_at, '%Y%m%d')::INTEGER AS opened_date_key`.

### `drill_across` (exercise) Two facts, one report

**Goal.** Compare two processes at a shared grain.

```sql scaffold
-- Exercise: two facts, one report
--
-- Goal: which city needs the most support, for its number of bookings?
--
-- fct_bookings, fct_tickets, dim_listing_history and dim_date exist already.
--
-- Task:
--   Create the table city_support for 2020, with one row per city and month in
--   which there was a booking or a ticket, and the columns
--     city_name
--     month                  1 to 6. Bookings count in the month of booking,
--                            tickets in the month they were opened.
--     bookings               any state (0 when none)
--     tickets                (0 when none)
--     tickets_per_booking    tickets divided by bookings, NULL when there
--                            were no bookings. You may round it to 2
--                            decimals.
--
-- Check it: press v. bookings adds up to 358 and tickets to 65.

CREATE OR REPLACE TABLE city_support AS
WITH b AS (
  SELECT l.city_name, d.month, count(*) AS bookings
  FROM fct_bookings f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  JOIN dim_date d            ON d.date_key = f.booked_date_key
  WHERE d.year = 2020
  GROUP BY ALL
)
SELECT city_name, month, bookings
FROM b;
-- TODO: summarize fct_tickets in the same way, then join the two results
```

```sql solution
CREATE OR REPLACE TABLE city_support AS
WITH b AS (
  SELECT l.city_name, d.month, count(*) AS bookings
  FROM fct_bookings f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  JOIN dim_date d            ON d.date_key = f.booked_date_key
  WHERE d.year = 2020
  GROUP BY ALL
), t AS (
  SELECT l.city_name, d.month, count(*) AS tickets
  FROM fct_tickets f
  JOIN dim_listing_history l ON l.listing_key = f.listing_key
  JOIN dim_date d            ON d.date_key = f.opened_date_key
  WHERE d.year = 2020
  GROUP BY ALL
)
SELECT city_name,
       month,
       coalesce(b.bookings, 0) AS bookings,
       coalesce(t.tickets, 0)  AS tickets,
       coalesce(t.tickets, 0) / nullif(b.bookings, 0) AS tickets_per_booking
FROM b
FULL JOIN t USING (city_name, month);
```

```sql wrong a left join loses months with tickets and no bookings
CREATE OR REPLACE TABLE city_support AS
WITH b AS (SELECT city_name, month, count(*) AS bookings FROM fct_bookings f JOIN dim_listing_history USING (listing_key) JOIN dim_date d ON d.date_key = f.booked_date_key WHERE year = 2020 GROUP BY ALL),
t AS (SELECT city_name, month, count(*) AS tickets FROM fct_tickets f JOIN dim_listing_history USING (listing_key) JOIN dim_date d ON d.date_key = f.opened_date_key WHERE year = 2020 GROUP BY ALL)
SELECT city_name, month, bookings, coalesce(tickets, 0) AS tickets, coalesce(tickets, 0) / bookings AS tickets_per_booking FROM b LEFT JOIN t USING (city_name, month);
```

**Verifier.** `columns`, `unique` on `city_name, month`, `matches` on the two totals, `matches` on all rows (the ratio rounded to 2 places). The scaffold fails: two columns are missing.

**Hints.**
1. Do not join the two facts to each other. Make two small results with the same columns, city and month, and join those.
2. Copy the CTE `b` to a CTE `t` that reads `fct_tickets` and joins `dim_date` on `opened_date_key`. Join with `FULL JOIN ... USING (city_name, month)`, because either side can have a month the other does not.
3. `SELECT city_name, month, coalesce(b.bookings, 0) AS bookings, coalesce(t.tickets, 0) AS tickets, coalesce(t.tickets, 0) / nullif(b.bookings, 0) AS tickets_per_booking FROM b FULL JOIN t USING (city_name, month)`.

### `bridge_tables` (lesson) Bridge tables

**Goal.** Model a many-to-many relationship, and choose between counting in full and sharing by weight.

**Outline.**
1. *The problem.* A listing has several amenities and an amenity belongs to many listings. One column in `dim_listing` cannot hold that.
2. *The bridge.* A table with one row per pair: `listing_id, amenity_id`. It sits between the dimension and the amenity list.
3. *It fans out, on purpose.* A booking of a listing with wifi and a pool shows under both. Each line is right. The lines do not add up to the total. Say so in the report.
4. *For yes/no questions use `EXISTS`.* "Revenue of listings with a kitchen or a pool" must count each booking once.
5. *Weights.* When the money must be shared, give each bridge row a **weight**, and let the weights of one listing sum to 1. Then `sum(amount * weight)` adds up to the total.
6. *Which one?* "Money that involved X": no weight. "Money that belongs to X": weight.

**Diagram.** Listing 14 in the middle, three hosts with 0.5, 0.3 and 0.2 on the lines to them, and an amount of 1,000,000 split into 500,000, 300,000 and 200,000.

**Worked example.** Listing 14's rows in `app.listing_hosts`, the weights, and one real booking of that listing split over its hosts.

### `bridge_amenities` (exercise) Revenue by amenity

**Goal.** Query through a bridge, and avoid its double counting in a yes/no question.

```sql scaffold
-- Exercise: revenue by amenity
--
-- Goal: what do listings with each amenity earn?
--
-- fct_bookings and dim_listing_history exist already. The bridge is
-- app.listing_amenities, with one row per listing and amenity.
--
-- Task:
--   1. Create the table amenity_revenue for bookings with state 'checked_out',
--      with one row per amenity and the columns
--        amenity_name
--        revenue_vnd    revenue of the listings that have the amenity
--   2. Create the table kitchen_or_pool with one row and one column
--        revenue_vnd    revenue of the listings with a kitchen, a pool, or
--                       both, with every booking counted once
--
-- Check it: press v. The rows of the first table add up to more than the total
-- revenue. That is expected: a listing with four amenities is in four rows.

CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h   ON h.listing_key = f.listing_key
JOIN app.listing_amenities x ON x.listing_id = h.listing_id
JOIN app.amenities a         ON a.id = x.amenity_id
WHERE f.state = 'checked_out'
GROUP BY a.amenity_name;

CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(revenue_vnd) AS revenue_vnd
FROM amenity_revenue
WHERE amenity_name IN ('kitchen', 'pool');
-- TODO: a listing with a kitchen AND a pool is counted twice in this second table
```

```sql solution
CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h   ON h.listing_key = f.listing_key
JOIN app.listing_amenities x ON x.listing_id = h.listing_id
JOIN app.amenities a         ON a.id = x.amenity_id
WHERE f.state = 'checked_out'
GROUP BY a.amenity_name;

CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
WHERE f.state = 'checked_out'
  AND EXISTS (
    SELECT 1
    FROM app.listing_amenities x
    JOIN app.amenities a ON a.id = x.amenity_id
    WHERE x.listing_id = h.listing_id
      AND a.amenity_name IN ('kitchen', 'pool')
  );
```

```sql wrong counts only listings that have both
CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name, sum(f.amount_vnd) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key)
JOIN app.listing_amenities x ON x.listing_id = h.listing_id JOIN app.amenities a ON a.id = x.amenity_id WHERE f.state = 'checked_out' GROUP BY ALL;
CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT sum(f.amount_vnd) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key) WHERE f.state = 'checked_out'
AND h.listing_id IN (SELECT listing_id FROM app.listing_amenities WHERE amenity_id = 2) AND h.listing_id IN (SELECT listing_id FROM app.listing_amenities WHERE amenity_id = 3);
```

```sql wrong filters on one of the two amenities
CREATE OR REPLACE TABLE amenity_revenue AS
SELECT a.amenity_name, sum(f.amount_vnd) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key)
JOIN app.listing_amenities x ON x.listing_id = h.listing_id JOIN app.amenities a ON a.id = x.amenity_id WHERE f.state = 'checked_out' GROUP BY ALL;
CREATE OR REPLACE TABLE kitchen_or_pool AS
SELECT revenue_vnd FROM amenity_revenue WHERE amenity_name = 'kitchen';
```

**Verifier.** `unique` on `amenity_name`, `matches` on `amenity_revenue`, `columns` on `kitchen_or_pool`, `matches` on its value. The scaffold passes the first table and fails `kitchen_or_pool`.

**Hints.**
1. The first table is done. For the second, the question about a listing is yes or no: does it have at least one of the two?
2. Leave the bridge out of the `FROM` clause, so no booking can repeat. Test it in `WHERE` with `EXISTS` or `IN`.
3. `... WHERE f.state = 'checked_out' AND h.listing_id IN (SELECT x.listing_id FROM app.listing_amenities x JOIN app.amenities a ON a.id = x.amenity_id WHERE a.amenity_name IN ('kitchen', 'pool'))`.

### `bridge_hosts` (exercise) Share revenue between hosts

**Goal.** Build a weighted bridge whose totals match the fact.

```sql scaffold
-- Exercise: share revenue between hosts
--
-- Goal: some listings have two or three hosts who share the income.
--
-- fct_bookings and dim_listing_history exist already. app.listing_hosts has
-- one row per listing and host, with share_pct from 1 to 100.
--
-- Task:
--   1. Create the table bridge_listing_host with the columns
--        listing_id
--        host_id
--        weight        the share as a fraction: 60 percent is 0.6
--   2. Create the table host_revenue for bookings with state 'checked_out',
--      with one row per host and the columns
--        host_name
--        revenue_vnd   the host's own share of the revenue
--
-- Check it: press v. The revenue of all hosts adds up to 993,750,000.

CREATE OR REPLACE TABLE bridge_listing_host AS
SELECT listing_id,
       host_id
FROM app.listing_hosts;
-- TODO: add the weight

CREATE OR REPLACE TABLE host_revenue AS
SELECT o.host_name,
       sum(f.amount_vnd) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
JOIN bridge_listing_host x ON x.listing_id = h.listing_id
JOIN app.hosts o           ON o.id = x.host_id
WHERE f.state = 'checked_out'
GROUP BY o.host_name;
-- TODO: each host gets the full amount now
```

```sql solution
CREATE OR REPLACE TABLE bridge_listing_host AS
SELECT listing_id,
       host_id,
       share_pct / 100 AS weight
FROM app.listing_hosts;

CREATE OR REPLACE TABLE host_revenue AS
SELECT o.host_name,
       sum(f.amount_vnd * x.weight) AS revenue_vnd
FROM fct_bookings f
JOIN dim_listing_history h ON h.listing_key = f.listing_key
JOIN bridge_listing_host x ON x.listing_id = h.listing_id
JOIN app.hosts o           ON o.id = x.host_id
WHERE f.state = 'checked_out'
GROUP BY o.host_name;
```

```sql wrong has the weight but does not use it
CREATE OR REPLACE TABLE bridge_listing_host AS SELECT listing_id, host_id, share_pct / 100 AS weight FROM app.listing_hosts;
CREATE OR REPLACE TABLE host_revenue AS
SELECT o.host_name, sum(f.amount_vnd) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key)
JOIN bridge_listing_host x ON x.listing_id = h.listing_id JOIN app.hosts o ON o.id = x.host_id WHERE f.state = 'checked_out' GROUP BY ALL;
```

```sql wrong splits equally and ignores the agreed shares
CREATE OR REPLACE TABLE bridge_listing_host AS SELECT listing_id, host_id, 1 / count(*) OVER (PARTITION BY listing_id) AS weight FROM app.listing_hosts;
CREATE OR REPLACE TABLE host_revenue AS
SELECT o.host_name, sum(f.amount_vnd * weight) AS revenue_vnd FROM fct_bookings f JOIN dim_listing_history h USING (listing_key)
JOIN bridge_listing_host x ON x.listing_id = h.listing_id JOIN app.hosts o ON o.id = x.host_id WHERE f.state = 'checked_out' GROUP BY ALL;
```

**Verifier.** `columns` and `unique` on `listing_id, host_id` for the bridge, a `no_rows` rule that the weights of each listing sum to 1 (rounded to 6 places), `matches` on the bridge, `unique` on `host_name`, `matches` on the total of `host_revenue`, `matches` on its rows (rounded to whole dong). The scaffold fails: no `weight` column, and hosts who share a listing each get all of its revenue.

**Hints.**
1. A share of 60 means 60 out of 100. Multiply every amount by the host's part before you add it up.
2. In DuckDB `60 / 100` is `0.6`, so `share_pct / 100 AS weight` is enough. (In some other databases it is 0, because both are whole numbers.)
3. Add `share_pct / 100 AS weight` to the bridge, and change the sum to `sum(f.amount_vnd * x.weight) AS revenue_vnd`.

### Quiz topics (Stage 8)

1. What makes a dimension conformed.
2. Reading a bus matrix: which facts can be compared by city.
3. The steps of drilling across, in order.
4. Why a full join is used.
5. When a relationship needs a bridge.
6. Why revenue by amenity adds up to more than the total.
7. What the weights of one listing must sum to.
8. `EXISTS` against a join for a yes/no question.

## Stage 9 — One big table and a final build

### `one_big_table` (lesson) When one big table is fine

**Goal.** Decide when to join everything into one wide table, and what it cannot do.

**Outline.**
1. *What it is.* The fact with all its dimension columns already joined. No joins left for the reader. Often called OBT.
2. *Why it works today.* Column stores such as DuckDB and Snowflake read only the columns a query uses and compress repeated text well.
3. *When it is fine.* One fact, one team, one dashboard or a spreadsheet export, rebuilt from the star each time.
4. *When it hurts.* Things with no facts vanish (a listing nobody booked). Two facts do not fit at one grain. A type 1 correction means updating every stored row that repeats the value, or rebuilding. The same definition gets copied into several big tables.
5. *Build it on top of the star.* The star holds the logic once. The big table is a view for readers.
6. *Name the columns for readers.* `guest_country` and `city_name`, not two columns called `country_name`.

**Diagram.** The star on the left with an arrow to one wide table on the right. Two listings with no bookings stand beside the wide table with a question mark.

**Worked example.** Booking 44 as one row of `obt_bookings`, with each column labelled by the table it came from.

### `obt_bookings` (exercise) Build one big table

**Goal.** Flatten a star without changing its grain.

```sql scaffold
-- Exercise: build one big table
--
-- Goal: a table the marketing team can use without writing a join.
--
-- fct_bookings, dim_guest, dim_listing_history and dim_date exist already.
--
-- Task:
--   Create the table obt_bookings with one row per booking, all 400, and the columns
--     booking_id
--     booked_on           DATE, from dim_date
--     booked_month_name   such as 'January'
--     check_in_on         DATE, from dim_date
--     guest_country       'Unknown' for unknown guests
--     city_name, region, room_type     as they were when the guest booked
--     platform, state, nights, amount_vnd
--
-- Check it: press v. The amounts add up to 1,306,100,000.

-- one row per booking
CREATE OR REPLACE TABLE obt_bookings AS
SELECT f.booking_id,
       f.platform,
       f.state,
       f.nights,
       f.amount_vnd
FROM fct_bookings f;
-- TODO: join the dimensions; one of them twice
```

```sql solution
-- one row per booking
CREATE OR REPLACE TABLE obt_bookings AS
SELECT f.booking_id,
       booked.full_date   AS booked_on,
       booked.month_name  AS booked_month_name,
       check_in.full_date AS check_in_on,
       g.country_name     AS guest_country,
       l.city_name,
       l.region,
       l.room_type,
       f.platform,
       f.state,
       f.nights,
       f.amount_vnd
FROM fct_bookings f
JOIN dim_date AS booked      ON booked.date_key = f.booked_date_key
JOIN dim_date AS check_in    ON check_in.date_key = f.check_in_date_key
JOIN dim_guest g             ON g.guest_key = f.guest_key
JOIN dim_listing_history l   ON l.listing_key = f.listing_key;
```

```sql wrong filters on is_current and loses bookings of old versions
CREATE OR REPLACE TABLE obt_bookings AS
SELECT f.booking_id, b.full_date AS booked_on, b.month_name AS booked_month_name, c.full_date AS check_in_on, g.country_name AS guest_country,
  l.city_name, l.region, l.room_type, f.platform, f.state, f.nights, f.amount_vnd
FROM fct_bookings f JOIN dim_date b ON b.date_key = f.booked_date_key JOIN dim_date c ON c.date_key = f.check_in_date_key
JOIN dim_guest g USING (guest_key) JOIN dim_listing_history l ON l.listing_key = f.listing_key AND l.is_current;
```

**Verifier.** `columns`, `unique` on `booking_id`, `matches` on the row count and total, `matches` on all rows. The scaffold fails: seven columns are missing.

**Hints.**
1. Every column you miss lives in a dimension. Add one join at a time, each on one key column. After each one the table must still have 400 rows.
2. Join `dim_date` twice, once per date key, and `dim_guest` and `dim_listing_history` on their keys. Inner joins are safe now, because every fact has a match, even the unknown guests.
3. `FROM fct_bookings f JOIN dim_date AS booked ON booked.date_key = f.booked_date_key JOIN dim_date AS check_in ON check_in.date_key = f.check_in_date_key JOIN dim_guest g ON g.guest_key = f.guest_key JOIN dim_listing_history l ON l.listing_key = f.listing_key`.

### `obt_blind_spot` (exercise) What the big table cannot see

**Goal.** Notice that things without facts are missing from one big table.

```sql scaffold
-- Exercise: what the big table cannot see
--
-- Goal: how many listings do we have in each city, and how many of them were
-- never booked?
--
-- fct_bookings, dim_listing_history and obt_bookings exist already.
-- obt_bookings has only bookings, so a listing with none is not in it.
--
-- Task:
--   Create the table listings_per_city with one row per city and the columns
--     city_name
--     listings        listings in the city
--     never_booked    listings without a single booking, in any state
--
-- Check it: press v. listings adds up to 24.

CREATE OR REPLACE TABLE listings_per_city AS
SELECT l.city_name,
       count(DISTINCT l.listing_id) AS listings,
       0 AS never_booked
FROM fct_bookings f
JOIN dim_listing_history l ON l.listing_key = f.listing_key
GROUP BY l.city_name;
-- TODO: start from the dimension
```

```sql solution
CREATE OR REPLACE TABLE listings_per_city AS
WITH booked AS (
  SELECT DISTINCT h.listing_id
  FROM fct_bookings f
  JOIN dim_listing_history h ON h.listing_key = f.listing_key
)
SELECT l.city_name,
       count(*) AS listings,
       count(*) FILTER (WHERE booked.listing_id IS NULL) AS never_booked
FROM dim_listing_history l
LEFT JOIN booked ON booked.listing_id = l.listing_id
WHERE l.is_current
GROUP BY l.city_name;
```

```sql wrong checks the current version only, not the listing
CREATE OR REPLACE TABLE listings_per_city AS
SELECT l.city_name, count(*) AS listings, count(*) FILTER (WHERE NOT EXISTS (SELECT 1 FROM fct_bookings f WHERE f.listing_key = l.listing_key)) AS never_booked
FROM dim_listing_history l WHERE l.is_current GROUP BY ALL;
```

```sql wrong counts versions instead of listings
CREATE OR REPLACE TABLE listings_per_city AS
SELECT city_name, count(*) AS listings, 0 AS never_booked FROM dim_listing_history GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `city_name`, `matches` on `city_name, listings`, `matches` on `city_name, never_booked`. The scaffold fails both `matches` rules: it counts 22 listings and no unbooked ones.

**Hints.**
1. Which of your tables has a row for a listing that nobody booked?
2. Start from the current rows of `dim_listing_history`: one per listing. A listing counts as booked if **any** of its versions appears in the fact.
3. Make a CTE with `SELECT DISTINCT h.listing_id FROM fct_bookings f JOIN dim_listing_history h ON h.listing_key = f.listing_key`. LEFT JOIN it to the current listings and count the rows without a match.

### `design_process` (lesson) Design a model in four steps

**Goal.** Go from a request to a list of tables with a fixed set of questions.

**Outline.**
1. *Four steps, in this order.* Pick the process. Declare the grain. Choose the dimensions. Choose the measures. This is Kimball's order.
2. *An example, start to end.* Payments. Process: a guest pays. Grain: one row per payment. Dimensions: date, guest, listing version, kind of payment. Measure: `amount_vnd`.
3. *Reuse before you build.* Which dimensions exist already? For a fact that belongs to a booking, `fct_bookings` already holds the right keys.
4. *The checks to write every time.* The grain is unique. Every key finds its dimension. The row count and total match the source. These are the checks this course ran on you.
5. *Where the checks go in real work.* dbt has tests named `unique`, `not_null` and `relationships` for this. Name dbt without a link.
6. *What comes next.* The next courses in the path, and what to put in a portfolio.

**Diagram.** Four boxes in a row, process, grain, dimensions, measures, with the payments answers under each.

**Worked example.** The payments design above, as the comment block you would put at the top of `fct_payments.sql`.

### `fct_reviews` (exercise) Final build: the reviews fact

**Goal.** Design and build a fact table with little help.

```sql scaffold
-- Exercise: final build, the reviews fact
--
-- Goal: the company wants to know what makes guests happy. Build the fact
-- table for reviews.
--
-- fct_bookings, dim_guest, dim_listing_history and dim_date exist already.
--
-- The four steps:
--   Process      a guest writes a review
--   Grain        one row per review
--   Dimensions   who wrote it, which listing, and when
--   Measure      the rating
--
-- Task:
--   Create the table fct_reviews with the columns
--     review_id            app.reviews.id
--     booking_id
--     guest_key            the guest of the booking
--     listing_key          the version of the listing that was booked
--     reviewed_date_key    the day the review was written, such as 20200104
--     rating
--
-- Check it: press v. Expect 181 rows.

-- TODO: write the whole statement
```

```sql solution
-- one row per review
CREATE OR REPLACE TABLE fct_reviews AS
SELECT r.id AS review_id,
       r.booking_id,
       f.guest_key,
       f.listing_key,
       strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key,
       r.rating
FROM app.reviews r
JOIN fct_bookings f ON f.booking_id = r.booking_id;
```

```sql wrong looks up the listing version on the review day
CREATE OR REPLACE TABLE fct_reviews AS
SELECT r.id AS review_id, r.booking_id, f.guest_key, h.listing_key, strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key, r.rating
FROM app.reviews r JOIN fct_bookings f ON f.booking_id = r.booking_id JOIN app.bookings b ON b.id = r.booking_id
JOIN dim_listing_history h ON h.listing_id = b.listing_id AND r.created_at::DATE >= h.valid_from AND r.created_at::DATE < h.valid_to;
```

**Verifier.** `columns`, `unique` on `review_id`, `unique` on `booking_id`, `relationship` for the three keys, `matches` on review, `guest_id`, `listing_id` and `valid_from` read through the dimensions, `matches` on date and rating. The scaffold fails: the file has no SQL statements.

**Hints.**
1. A review belongs to a booking, and `fct_bookings` already knows the guest and the listing version of every booking.
2. Join `app.reviews` to `fct_bookings` on `booking_id` and take both keys from there. No date range is needed.
3. `CREATE OR REPLACE TABLE fct_reviews AS SELECT r.id AS review_id, r.booking_id, f.guest_key, f.listing_key, strftime(r.created_at, '%Y%m%d')::INTEGER AS reviewed_date_key, r.rating FROM app.reviews r JOIN fct_bookings f ON f.booking_id = r.booking_id;`

### `final_report` (exercise) Final build: the report

**Goal.** Combine three facts and a dimension in one correct report.

```sql scaffold
-- Exercise: final build, the report
--
-- Goal: one table for the founder. Per region: money, happiness and support.
--
-- fct_bookings, fct_reviews, fct_tickets and dim_listing_history exist already.
--
-- Task:
--   Create the table region_report with one row per region and the columns
--     region
--     stays               bookings with state 'checked_out'
--     revenue_vnd         their total amount
--     reviews             number of reviews
--     avg_rating          average of all ratings in the region
--     review_rate         reviews divided by stays
--     tickets             number of tickets
--   You may round avg_rating and review_rate to 2 decimals.
--
-- Remember: aggregate first, then join. Divide last.
--
-- Check it: press v. Expect 4 rows.

-- TODO: write the whole statement
```

```sql solution
-- one row per region
CREATE OR REPLACE TABLE region_report AS
WITH s AS (
  SELECT l.region, count(*) AS stays, sum(f.amount_vnd) AS revenue_vnd
  FROM fct_bookings f JOIN dim_listing_history l ON l.listing_key = f.listing_key
  WHERE f.state = 'checked_out'
  GROUP BY l.region
), r AS (
  SELECT l.region, count(*) AS reviews, avg(f.rating) AS avg_rating
  FROM fct_reviews f JOIN dim_listing_history l ON l.listing_key = f.listing_key
  GROUP BY l.region
), t AS (
  SELECT l.region, count(*) AS tickets
  FROM fct_tickets f JOIN dim_listing_history l ON l.listing_key = f.listing_key
  GROUP BY l.region
)
SELECT region,
       s.stays,
       s.revenue_vnd,
       coalesce(r.reviews, 0) AS reviews,
       r.avg_rating,
       coalesce(r.reviews, 0) / nullif(s.stays, 0) AS review_rate,
       coalesce(t.tickets, 0) AS tickets
FROM s
LEFT JOIN r USING (region)
LEFT JOIN t USING (region);
```

```sql wrong joins the facts to each other
CREATE OR REPLACE TABLE region_report AS
SELECT l.region, count(DISTINCT f.booking_id) AS stays, sum(f.amount_vnd) AS revenue_vnd, count(DISTINCT r.review_id) AS reviews, avg(r.rating) AS avg_rating,
  count(DISTINCT r.review_id) / count(DISTINCT f.booking_id) AS review_rate, count(DISTINCT t.ticket_id) AS tickets
FROM fct_bookings f JOIN dim_listing_history l USING (listing_key) LEFT JOIN fct_reviews r USING (booking_id) LEFT JOIN fct_tickets t ON t.listing_key = f.listing_key
WHERE f.state = 'checked_out' GROUP BY ALL;
```

**Verifier.** `columns`, `unique` on `region`, `matches` on stays and revenue, `matches` on reviews with the average rounded to 2 places, `matches` on the review rate rounded to 2 places, `matches` on tickets. One rule per part, so the learner sees which CTE is wrong. The scaffold fails: the file has no SQL statements.

**Hints.**
1. Three facts, so three CTEs. Each one joins `dim_listing_history` and groups by region. Then join three small results.
2. `s` for stays and revenue from `fct_bookings` (only `checked_out`), `r` for `count(*)` and `avg(rating)` from `fct_reviews`, `t` for tickets. Join them `USING (region)`.
3. Final select: `SELECT region, s.stays, s.revenue_vnd, r.reviews, r.avg_rating, r.reviews / s.stays AS review_rate, t.tickets FROM s LEFT JOIN r USING (region) LEFT JOIN t USING (region)`.

### Quiz topics (Stage 9)

1. What one big table is, next to a star.
2. A situation where it is a good choice.
3. A question it cannot answer (things with no facts).
4. Why it should be built from the star.
5. The four design steps in order.
6. The grain of a payments fact.
7. Which checks prove a new fact table (unique grain, matching keys, reconciled total).
8. Where to get the keys for a fact that belongs to a booking.

## Appendix: tested code

Copy these files as they are. The first command in "Rules for builders" does it.

```python verifier/model.py
"""ModelVerifier: run the learner's SQL file in a fresh in-memory DuckDB, then check the tables it built.

Reads `model_checks` from the matching curriculum.yaml item:

    - id: fct_bookings
      type: exercise
      verifier: model
      model_checks:
        setup: [dim_guest, dim_listing]     # earlier exercises; their solutions are run first
        rules:
          - {type: unique, table: fct_bookings, columns: [booking_id]}

Two databases are built for every check. Both get data/load.sql and the solutions of the
`setup` items. Then one runs the learner's file and the other runs the item's own solution.
`matches` runs one query in both and compares the rows. Nothing is written to disk.

Rule types (any rule may set `message:`, the fix in one sentence, shown first when it fails):
  - columns: `table` exists and has every name in `columns` (any order, any case, extras allowed).
    When it fails, the rules after it are skipped.
  - unique: `table` is not empty, and the `columns` together are never NULL and never repeat (the grain).
  - relationship: every `column` of `table` is not NULL and exists in `to_column` of `to`.
  - no_rows: `sql` returns no rows.
  - matches: `sql` returns the same rows in both databases, in any order. With `hide: true` the
    message counts the wrong rows and does not show them (for answer tables).
  - rerun: run the learner's file a second time. Rules after it check the tables again.
"""

import contextlib
import os
from collections import Counter
from datetime import date, datetime, time
from decimal import Decimal
from pathlib import Path

import duckdb
import yaml

from learn_engine import BaseVerifier, TestResult, VerifyResult

ROOT = Path(os.environ.get("COURSE_ROOT", Path(__file__).parent.parent))


def load_items(root: Path = ROOT) -> dict[str, dict]:
    stages = yaml.safe_load((root / "curriculum.yaml").read_text())["stages"]
    return {item["id"]: item for stage in stages for item in stage["items"]}


def solution_path(item: dict, root: Path = ROOT) -> Path:
    return root / item["original"].replace("originals/", "solutions/", 1)


def run_script(con, sql: str) -> int:
    """Run every statement and return how many there were (0 for a file of comments)."""
    statements = con.extract_statements(sql)
    for statement in statements:
        con.execute(statement)
    return len(statements)


def prepare(con, item: dict, items: dict[str, dict], root: Path = ROOT) -> None:
    """Load the app tables, then the course's own version of every table in `setup`."""
    with contextlib.chdir(root):
        run_script(con, (root / "data/load.sql").read_text())
        for setup_id in item["model_checks"].get("setup", []):
            run_script(con, solution_path(items[setup_id], root).read_text())


def _plain(value):
    """One form per value, so SUM (HUGEINT), DOUBLE and DECIMAL compare equal, and a midnight TIMESTAMP equals its DATE."""
    if isinstance(value, bool) or value is None:
        return value
    if isinstance(value, (int, float, Decimal)):
        return round(float(value), 4)
    if isinstance(value, datetime) and value.time() == time(0):
        return value.date()
    return value


def _show(row, names=()) -> str:
    def one(v):
        if v is None:
            return "NULL"
        if isinstance(v, float):
            return f"{v:.4f}".rstrip("0").rstrip(".")
        if isinstance(v, str) and v.isdigit():
            return f"'{v}'"  # so that text '20200104' does not look like the number 20200104
        return v.isoformat(" ") if isinstance(v, datetime) else v.isoformat() if isinstance(v, date) else str(v)
    if names:
        return "(" + ", ".join(f"{n} = {one(v)}" for n, v in zip(names, row, strict=True)) + ")"
    return "(" + ", ".join(one(v) for v in row) + ")"


def _rows(con, sql: str) -> list[tuple]:
    return [tuple(_plain(v) for v in row) for row in con.execute(sql).fetchall()]


def _columns(con, table: str) -> list[str]:
    return [d[0].lower() for d in con.execute(f"SELECT * FROM {table} LIMIT 0").description]


def _check_columns(rule, con, ref):
    have = _columns(con, rule["table"])
    missing = [c for c in rule["columns"] if c.lower() not in have]
    return f"{rule['table']} has columns", f"missing: {', '.join(missing)}" if missing else ""


def _check_unique(rule, con, ref):
    table, cols = rule["table"], ", ".join(rule["columns"])
    name = f"one row per {cols} in {table}"
    if not _rows(con, f"SELECT 1 FROM {table} LIMIT 1"):
        return name, f"{table} is empty"
    nulls = " OR ".join(f"{c} IS NULL" for c in rule["columns"])
    if n := _rows(con, f"SELECT count(*) FROM {table} WHERE {nulls}")[0][0]:
        return name, f"{n:.0f} row(s) have NULL in {cols}"
    dup = _rows(con, f"SELECT {cols}, count(*) FROM {table} GROUP BY {cols} HAVING count(*) > 1 ORDER BY {cols} LIMIT 1")
    return name, f"{cols} = {_show(dup[0][:-1])} appears {dup[0][-1]:.0f} times" if dup else ""


def _check_relationship(rule, con, ref):
    t, c, to, tc = rule["table"], rule["column"], rule["to"], rule["to_column"]
    bad = _rows(con, f"SELECT f.{c}, count(*) FROM {t} f WHERE f.{c} IS NULL OR NOT EXISTS "
                     f"(SELECT 1 FROM {to} d WHERE d.{tc} = f.{c}) GROUP BY 1 ORDER BY 1 LIMIT 1")
    return (f"every {t}.{c} is in {to}.{tc}",
            f"{bad[0][1]:.0f} row(s) have {c} = {_show(bad[0][:1])[1:-1]}, which is not in {to}" if bad else "")


def _check_no_rows(rule, con, ref):
    rows = _rows(con, rule["sql"])
    if not rows:
        return rule["name"], ""
    names = _columns(con, f"({rule['sql']})")
    return rule["name"], f"{len(rows)} row(s) break this, for example {_show(rows[0], names)}"


def _check_matches(rule, con, ref):
    got, want = Counter(_rows(con, rule["sql"])), Counter(_rows(ref, rule["sql"]))
    extra, missing = sorted((got - want).elements(), key=str), sorted((want - got).elements(), key=str)
    if not extra and not missing:
        return rule["name"], ""
    if rule.get("hide"):
        parts = [f"{len(missing)} of {sum(want.values())} row(s) are wrong or missing"] if missing else []
        parts += [f"{len(extra) - len(missing)} row(s) too many"] if len(extra) > len(missing) else []
        return rule["name"], "; ".join(parts)
    names = _columns(con, f"({rule['sql']})")
    parts = [f"{len(extra)} unexpected row(s), for example {_show(extra[0], names)}"] if extra else []
    parts += [f"{len(missing)} expected row(s) missing, for example {_show(missing[0], names)}"] if missing else []
    return rule["name"], "; ".join(parts)


RULES = {"columns": _check_columns, "unique": _check_unique, "relationship": _check_relationship,
         "no_rows": _check_no_rows, "matches": _check_matches}


class ModelVerifier(BaseVerifier):
    def verify(self, exercise_path: str) -> VerifyResult:
        items = load_items(ROOT)
        path = Path(exercise_path).resolve()
        item = next((i for i in items.values() if i.get("exercise") and (ROOT / i["exercise"]).resolve() == path), None)
        if item is None or not item.get("model_checks"):
            return VerifyResult(exercise_path, True, tests=[TestResult("checks", False, "no model_checks for this file in curriculum.yaml")])

        def done(*tests):
            return VerifyResult(exercise_path, True, tests=list(tests))

        learner_sql = path.read_text(encoding="utf-8")
        with duckdb.connect() as con, duckdb.connect() as ref:
            for c in (con, ref):
                prepare(c, item, items, ROOT)
            run_script(ref, solution_path(item, ROOT).read_text())

            def run_learner(label):
                try:
                    count = run_script(con, learner_sql)
                except duckdb.Error as e:
                    return TestResult(label, False, str(e).strip())
                return TestResult(label, count > 0, "" if count else "the file has no SQL statements yet")

            tests = [run_learner("run the file")]
            if not tests[0].passed:
                return done(*tests)
            suffix = ""
            for rule in item["model_checks"]["rules"]:
                if rule["type"] == "rerun":
                    tests.append(run_learner("run the file a second time"))
                    if not tests[-1].passed:
                        break
                    suffix = " (after the second run)"
                    continue
                try:
                    name, problem = RULES[rule["type"]](rule, con, ref)
                    message = f"{rule['message']} ({problem})" if problem and rule.get("message") else problem
                except duckdb.Error as e:
                    name = rule.get("name") or f"{rule['type']} on {rule['table']}"
                    problem = message = str(e).strip().splitlines()[0]
                tests.append(TestResult(name + suffix, not problem, message))
                if problem and rule["type"] == "columns":
                    break  # the rules below would only repeat "column not found"
            return done(*tests)
```

```python play.py
#!/usr/bin/env python3
"""Open a DuckDB shell on the tables an exercise starts from.

    python play.py fct_bookings

Builds playground/<exercise id>.duckdb (the app tables plus the course's own version of the
tables from earlier exercises), then starts the `duckdb` shell from this environment.
In the shell, run your file with:  .read exercises/stage2/fct_bookings.sql
"""
import os
import subprocess
import sys
from pathlib import Path

import duckdb

from verifier.model import ROOT, load_items, prepare


def build(item_id: str) -> Path:
    items = load_items(ROOT)
    item = items.get(item_id)
    if not item or item["type"] != "exercise":
        sys.exit("Usage: python play.py <exercise id>\n  " + "\n  ".join(i for i, v in items.items() if v["type"] == "exercise"))
    path = ROOT / "playground" / f"{item_id}.duckdb"
    path.parent.mkdir(exist_ok=True)
    try:
        if path.exists():
            duckdb.connect(path).close()  # raises IOException when another shell has it open
        path.unlink(missing_ok=True)
        with duckdb.connect(path) as con:
            prepare(con, item, items, ROOT)
    except duckdb.IOException:
        sys.exit(f"{path.name} is open in another window. Close that DuckDB shell with .quit, then try again.")
    return path


if __name__ == "__main__":
    db = build(sys.argv[1] if len(sys.argv) > 1 else "")
    exe = Path(sys.executable).with_name("duckdb.exe" if os.name == "nt" else "duckdb")
    print(f"Tables for {sys.argv[1]} are ready. Type .tables to list them, .quit to leave.", flush=True)
    sys.exit(subprocess.call([str(exe), str(db)], cwd=ROOT))
```

```python extract_spec.py
#!/usr/bin/env python3
"""Write the exercise files that SPEC.md defines. Run it from the repo root: python extract_spec.py [id ...]

For every exercise: exercises/, originals/ and solutions/ (.sql), hints/ (.md) and
tests/wrong/<id>_<n>.sql, one file per typical wrong answer. Existing hint files are kept.
"""
import re
import sys
from pathlib import Path

import yaml

spec = Path("SPEC.md").read_text()
sections = dict(re.findall(r"^### `(\w+)`[^\n]*\n(.*?)(?=^###? |\Z)", spec, re.S | re.M))


def blocks(text, tag):
    return re.findall(rf"^```sql {tag}[^\n]*\n(.*?)^```$", text, re.S | re.M)


def write(path, text):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


for stage in yaml.safe_load(Path("curriculum.yaml").read_text())["stages"]:
    for item in stage["items"]:
        if item["type"] != "exercise" or (sys.argv[1:] and item["id"] not in sys.argv[1:]):
            continue
        text = sections[item["id"]]
        scaffold, solution = blocks(text, "scaffold")[0], blocks(text, "solution")[0]
        write(item["exercise"], scaffold)
        write(item["original"], scaffold)
        write(item["original"].replace("originals/", "solutions/", 1), solution)
        for n, wrong in enumerate(blocks(text, "wrong")):
            write(f"tests/wrong/{item['id']}_{n}.sql", wrong)
        if Path(item["hints"]).exists():
            continue
        hints = re.findall(r"^\d\. (.*)$", text.split("**Hints.**")[1], re.M)
        write(item["hints"], "\n".join(f"## Hint {i}\n\n{h}\n" for i, h in enumerate(hints, 1)))
```

```python tests/test_solutions.py
"""Every exercise: the scaffold fails, the solution passes, and each typical wrong answer fails."""
import shutil
from pathlib import Path

import pytest

from verifier import model

ROOT = Path(__file__).resolve().parent.parent
EXERCISES = [i for i in model.load_items(ROOT).values() if i["type"] == "exercise"]
WRONG = [(i, p) for i in EXERCISES for p in sorted((ROOT / "tests/wrong").glob("*.sql")) if p.stem.rsplit("_", 1)[0] == i["id"]]


@pytest.fixture
def check(tmp_path, monkeypatch):
    """Run the verifier on `sql` as if it were the learner's file, in a copy of the course."""
    for name in ("data", "solutions"):
        shutil.copytree(ROOT / name, tmp_path / name)
    shutil.copy(ROOT / "curriculum.yaml", tmp_path)
    monkeypatch.setattr(model, "ROOT", tmp_path)

    def run(item, sql):
        path = tmp_path / item["exercise"]
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(sql)
        return model.ModelVerifier().verify(str(path))
    return run


@pytest.mark.parametrize("item", EXERCISES, ids=lambda i: i["id"])
def test_scaffold_fails_and_solution_passes(item, check):
    assert not check(item, (ROOT / item["original"]).read_text()).passed
    result = check(item, model.solution_path(item, ROOT).read_text())
    assert result.passed, [(t.name, t.message) for t in result.failed_tests]


@pytest.mark.parametrize("item, path", WRONG, ids=lambda v: v.stem if isinstance(v, Path) else "")
def test_wrong_answer_fails(item, path, check):
    assert not check(item, path.read_text()).passed


def test_failure_example_names_its_columns_unless_hidden(check):
    items = model.load_items(ROOT)
    shown = check(items["fct_bookings"], (ROOT / "tests/wrong/fct_bookings_0.sql").read_text())
    assert any("(bookings = " in t.message for t in shown.failed_tests), [t.message for t in shown.failed_tests]
    hidden = check(items["classify_columns"], (ROOT / "tests/wrong/classify_columns_0.sql").read_text())
    assert hidden.failed_tests and not any(" = " in t.message for t in hidden.failed_tests)
```
