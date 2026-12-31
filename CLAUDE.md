@AGENTS.md

Everything below is the authoring guide: it applies only when a maintainer asks you to change the course itself, not when you help a learner.

# learn_data_modeling: authoring guide

An interactive terminal course for Kimball-style dimensional modeling (`modeling-learn`). Learners write plain SQL files. A verifier runs each file in DuckDB 2.0.1 and checks the tables it builds. Everything is offline.

Learners know `SELECT`, `JOIN`, `GROUP BY`, CTEs and basic window functions. Do not teach those again. Do remind them in one line where a lesson uses `lead`, `FILTER`, `unnest` or `EXISTS`.

The course runs on the shared engine, [learn_engine](https://github.com/marks-mentorships/learn_engine) v0.1.2. This repo holds the content, `verifier/`, `play.py` and a short `cli/main.py`. Words are defined in [GLOSSARY.md](GLOSSARY.md).

`SPEC.md` is the design record: every item with its outline or scaffold, solution, wrong answers and hints. When you change an exercise, change `SPEC.md` too.

## Files for one item

| What | Path |
|---|---|
| Lesson page | `lessons/stageN/<id>.md` (lesson items only; exercises point at the lesson they practise) |
| Exercise | `exercises/stageN/<id>.sql`: the file the learner edits. The task is in the comments at the top |
| Scaffold | `originals/stageN/<id>.sql`: the same content; `x` restores it |
| Reference solution | `solutions/stageN/<id>.sql`: used by the verifier at run time, so it ships with the course |
| Hints | `hints/stageN/<id>.md`: exactly 3 `## Hint N` sections. Hint 3 gives nearly the whole answer |
| Check rules | `model_checks` on the item in `curriculum.yaml` |
| Typical wrong answers | `tests/wrong/<id>_<n>.sql`: each must fail |
| Quiz | `quiz/stageN.yaml`, attached to the stage's last item, which is always an exercise |
| Drawings | `drawings/src/stageN/<id>/NN_name.js`, rendered to `images/stageN/<id>/NN_name.png` |
| Source data | `data/*.csv`, loaded by `data/load.sql`, written by `data/generate.py` |

`python extract_spec.py [id ...]` writes the exercise, original, solution and wrong-answer files from `SPEC.md`, for all exercises or only the ids you name. It overwrites those files. It writes a hint file only when there is none, so edit existing hints by hand.

Hints are plain Markdown with no build step. In an extracted hint file, put the SQL of Hint 3 in a code block.

## Writing style

- Short, plain sentences. Active voice. One idea per sentence. Bold a term the first time you define it.
- Show the query, then its real output, then say what to notice.
- No filler words, no hype, no em dashes in the text.
- Use the same word for the same thing: **grain**, **fact table**, **dimension**, **measure**, **attribute**, **surrogate key**, **natural key**, **version** (one row of a type 2 dimension).
- Say "one row per ..." whenever you introduce a table.
- Never write "simply" or "just". If it were simple, there would be no lesson.

**Lesson page:** `# Title`, short sections with `##` headings, at least the one diagram named in `SPEC.md`, a worked example with real rows, a `## Common mistakes` list, and the last line ``Press `n` to move on.``

**Exercise file:** `-- Exercise: ...`, then `Goal`, what exists already, `Task` with every table and column name, `Tip` when a function is new, `Check it` with the number of rows to expect. Then SQL that starts the learner off, and `-- TODO` for what is missing.

## The data

- A homestay booking app. "Today" is 2020-06-30. `app.listings_20200701` is the next day's export.
- The CSV files are the source of truth. Every number in a lesson, hint or scaffold comes from a query on them. Never write a number from memory.
- Bookings 43 and 44 match the learn-data comic. Keep them.
- `SPEC.md` lists the cases planted in the data and the mistake each one catches. If you change `data/generate.py`, run it, run the tests, and check every number in the texts.
- Source tables are in the schema `app`. Tables the learner builds are in the default schema.

## SQL conventions

- `CREATE OR REPLACE TABLE name AS`, one statement per table. The first comment states the grain: `-- one row per booking`.
- Prefixes: `dim_`, `fct_`, `bridge_`, `obt_`. Keys end in `_key` (surrogate) or `_id` (from the app). Money ends in `_vnd`.
- Unknown members have key `-1` and the text `Unknown`. No fact has a NULL key.
- Date keys are whole numbers: `20200104`.
- Type 2 ranges are half-open: `valid_from <= d AND d < valid_to`. The latest version ends at `DATE '9999-12-31'`. Never use `BETWEEN` with them.
- Never use `current_date`, `now()`, `random()` or `hash()` in a solution or a rule.
- Join a dimension to a fact on its key only. Aggregate a second fact before joining it.

DuckDB facts to get right: `7 / 2` is `3.5`, `10 / 0` is `inf`, `range` leaves out its end and `generate_series` includes it, both return TIMESTAMP for dates, `isodow` gives Saturday 6 and Sunday 7.

To copy shell output into a lesson, build the database first, then use the venv's DuckDB with the agent format off:

```bash
.venv/bin/python play.py <id> </dev/null
.venv/bin/duckdb -no-agent playground/<id>.duckdb -c ".read solutions/stageN/<id>.sql" -c "SELECT ..."
```

The database starts with the app tables and the `setup` tables of that exercise. The `.read` line adds the exercise's own result; leave it out if you do not need it. `.tables` and `DESCRIBE` print colour codes even into a pipe: remove them with `| sed $'s/\x1b\\[[0-9;]*m//g'`.

## Check rules

The verifier is `verifier/model.py`, class `ModelVerifier`, `verifier: model`. For each check it builds two in-memory databases, runs the learner's file in one and the solution in the other, and applies the rules in order.

```yaml
model_checks:
  setup: [dim_guest_keyed, dim_date, scd2_build]   # earlier exercises, in order; their solutions run first
  rules:
    - {type: columns, table: fct_bookings, columns: [booking_id, guest_key]}
    - {type: unique, table: fct_bookings, columns: [booking_id]}
    - {type: relationship, table: fct_bookings, column: guest_key, to: dim_guest, to_column: guest_key}
    - {type: no_rows, name: "every booking is there", sql: "SELECT ..."}
    - {type: matches, name: "every booking", sql: "SELECT ...", message: "The fix in one sentence."}
    - {type: rerun}
```

- `columns` first. If it fails, the check stops there.
- `unique` is the grain, `relationship` is referential integrity. Both can pass on a table that lost rows, so always add a `matches` or `no_rows` rule.
- `matches` runs one query on the learner's tables and on the solution's tables. Do not write expected numbers in the rule.
- Do not compare surrogate key values alone. Join through the dimension and select the app's ids. Compare key values only when the task fixes their order.
- Round ratios and averages in the query, and say in the task what is expected.
- Use `hide: true` when the failing row would give the answer away.
- A failure message prints the column names of the query. Give every calculated column a short alias: `sum(amount_vnd) AS total_vnd`.
- Give `no_rows` queries an `ORDER BY`, so the example in the message is the same every time.
- `setup` must list every table the learner's file reads, including the tables that those solutions read.
- Split a long check into two or three rules, so a failure points at one part.

A new exercise needs a scaffold that fails, a solution that passes, and at least one typical wrong answer that fails. If you cannot think of a wrong answer, the exercise is too easy.

## Quizzes

The first line is the title the learner sees: `topic: "Stage 1: Grain"`. Then 8 to 12 questions per stage, from the topics in `SPEC.md`. Each has `id`, `difficulty`, `type` (`multiple_choice` with `a` to `d`, or `true_false`), `prompt`, `options`, `answer`, `explanation` and `related_item` (an item id from the same stage).

- Four options, unless the question is truly binary. Then use `true_false` with the options `a: "True"` and `b: "False"`.
- The correct option must not be the longest one.
- Spread the correct answers over a, b, c and d.
- The engine shuffles the options. In an explanation write "option b", which the engine changes to the letter the learner saw. Never write "the first option", "(b)" or "all of the above".
- Start question ids with the stage (`stage2_01`): an id may appear only once in the course.
- Prefer a tiny table and "what does this return?" over definitions.

## Building lessons and drawings

Run everything from the repo root. Commit the source and the built file together: `.md` with `.html`, `.js` with `.png`.

**One lesson page.** Write `lessons/stageN/<id>.md`, then build it. The page appears next to it as `<id>.html`, the file the course opens. Never edit `.html` by hand.

```bash
env -u VIRTUAL_ENV uv run python build_lessons.py lessons/stage0/what_is_modeling.md
```

**One drawing.** Write `drawings/src/stageN/<id>/NN_name.js` (`<id>` is the lesson, `NN` is `01`, `02`, ...), then render it. It needs Node 22.

```bash
~/.nvm/versions/node/v22.23.2/bin/node drawings/render.mjs drawings/src/stage0/what_is_modeling/01_app_to_star.js
```

Always name your files. Without a path, both commands rebuild every stage, including pages other people are working on.

Each drawing starts with three comment lines. `size` and `out` are required:

```js
// size: 2000x1100
// out: images/stage0/what_is_modeling/01_app_to_star.png
// Reader gets: one sentence, what the reader should understand at a glance.
```

The rest is JavaScript with the helpers from `drawings/render.mjs`: `rect ell line curve arrow highlight text lines cyl frame person signature`, the colours `INK GREY BLUE VIOLET`, and `W` and `H`. In the lesson, link the picture as `../../images/stageN/<id>/NN_name.png`, with alt text that says what it shows.

If `drawings/node_modules` is missing, run `npm install` and `npx playwright install chromium-headless-shell` in `drawings/`.

**Style.** Load the `draw-like-me` skill first.

- 2000 wide, 900 to 1200 tall. No title that repeats the heading of the page. Text 34 or bigger, because the page shows the picture at about 812 pixels.
- Ink on white, drawn by hand with rough.js, every word in the handwriting font. Lowercase labels; names from the code keep their case.
- At most one violet `highlight()`, on the point of the picture. Call it before the text it sits behind.
- At most one `BLUE` accent, for the arrow or circle that matters.
- Real rows from `data/`, checked with a query. No icons and no logos. People only through `person()`.
- Draw join lines before the boxes, and give each box `{fill:'#fff',fillStyle:'solid'}`, so lines never cross text. A line must not pass behind a box it does not belong to.
- End with `signature()`.
- Open every PNG after rendering. Fix cut-off text, overlaps and wrong values, then render again.

## Tests

```bash
uv run pytest                                    # everything
uv run pytest tests/test_solutions.py -k scd2    # some exercises
uv run modeling-learn lint                       # curriculum, files and quizzes agree
```

`tests/test_solutions.py` checks each exercise: the scaffold fails, the solution passes, every file in `tests/wrong/` fails. `tests/test_engine_smoke.py` walks the whole course through the real command, in a temporary copy.

## Rules for agents working in parallel

- Touch only your own stage: `lessons/stageN/`, `hints/stageN/`, `quiz/stageN.yaml`, `drawings/src/stageN/`, `images/stageN/`.
- `exercises/`, `originals/`, `solutions/` and `tests/wrong/` come from `SPEC.md`. If one is wrong, say so in your report; the lead changes `SPEC.md` and extracts again.
- Checks run in memory, so they can run at the same time. `progress.txt` is shared: set `STATE_DIR` to your own scratch folder before you run `modeling-learn`. Do not run `modeling-learn reset`: it restores every exercise and deletes `playground/`.
- Do not run `play.py` for the same exercise in two places at once: both write `playground/<id>.duckdb`.
- Do not edit `data/`, `verifier/`, `cli/`, `curriculum.yaml`, `play.py`, the tests or another stage. Do not rename or reorder items.
- Link only to public repos under `https://github.com/marks-mentorships/`. Open a link before you commit it.
