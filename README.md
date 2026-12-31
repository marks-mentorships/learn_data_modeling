# Learn Dimensional Modeling

An interactive course that runs in your terminal. You turn the messy tables of a homestay booking app into a clean star schema, one SQL file at a time, and the course checks every table you build.

It uses **DuckDB**, a small database that runs on your own computer. There is no account to create, no server to start and nothing to pay.

## Who it is for

Students and people early in their career who want to work as a data analyst, analytics engineer or data engineer. You can already write SQL with `JOIN`, `GROUP BY`, `WITH` and a simple window function. You do not need to know anything about data modeling.

## What you will be able to do

- Say what one row of a table means, and prove it with a query
- Build fact and dimension tables, and join them into a star schema
- Use surrogate keys, an "unknown" row and a date dimension
- Spot a join that counts money twice, and fix it
- Keep the history of things that change (slowly changing dimensions, type 1 and type 2)
- Choose between transaction, periodic snapshot and accumulating snapshot facts
- Compare two business processes through shared dimensions
- Model many-to-many relationships with a bridge table
- Decide when one big table is good enough

## What you need

- Mac, Linux, or Windows with WSL (Ubuntu)
- **Python 3.11 or newer**
- **Git**
- **uv**, the Python tool that installs the course. Check with `uv --version`. If it is missing, run the line below, then close the terminal and open it again.

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

You do not need Docker, and you do not need to install DuckDB yourself. The course installs the version it was tested with (2.0.1).

## Start

```bash
cd ~
git clone https://github.com/marks-mentorships/learn_data_modeling.git
cd learn_data_modeling
uv venv
source .venv/bin/activate
uv pip install -e .
modeling-learn
```

Next time:

```bash
cd ~/learn_data_modeling
source .venv/bin/activate
modeling-learn
```

The course remembers where you stopped.

## How it works

Keep the course open in one terminal and your code editor next to it.

1. Press `l` to read the lesson in your browser.
2. Open the exercise file, for example `exercises/stage2/dim_guest.sql`. The task is written at the top. Write your SQL below it.
3. Press `v`. The course runs your file in a new, empty database and checks your tables.
4. If a check fails, read its message, fix the file and press `v` again. When all checks pass, `modeling-learn list` shows the exercise as Done. Press `n` to move on.

A mistake in one exercise never breaks a later one. Each check starts from the course's own copy of the earlier tables.

To look around in the data, open a second terminal and run:

```bash
cd ~/learn_data_modeling
source .venv/bin/activate
python play.py dim_guest
```

This opens a DuckDB shell with the tables that the exercise starts from. Type `.tables` to list them and `.quit` to leave.

### Keys

| Key | Action |
| --- | --- |
| `l` | Open the lesson in your browser |
| `v` | Check your work |
| `h` | Show hints |
| `n` | Next item (an exercise must pass first) |
| `s` | Skip this exercise |
| `p` | Previous item |
| `c` | Open the full curriculum in your browser |
| `x` | Reset this exercise file |
| `r` | Start over from the first item |
| `q` | Quit |

## Study with an AI tutor

If you use an AI coding agent (Claude Code, Codex, Copilot, Cursor or Gemini CLI), the course has a tutor for it. Open the agent in the course folder and type:

```
tutor me
```

- The tutor asks a few questions to see what you already know. Then it teaches with one question at a time.
- Say `I'm stuck` when an exercise does not pass. The tutor checks your file with the course's own check and helps you find the mistake. It does not hand you the solution.
- Say `resume` next time. The tutor keeps your skill map in `tutor-state.md`, a private file that git ignores.
- Say `just tell me` if you want the answer to one question anyway.

You do not need an agent for the course. Everything works without one.

## Curriculum

10 stages, 56 items: 20 lessons and 36 exercises. Each stage ends with a short quiz.

| Stage | Lessons | Exercises | Topics |
| --- | --- | --- | --- |
| 0 Setup | 2 | 2 | What modeling is for, the app's tables, your first table |
| 1 Grain | 2 | 4 | What one row means, testing it, changing it |
| 2 Star schema | 2 | 5 | Facts, dimensions, measures, the star |
| 3 Keys and dates | 2 | 4 | Surrogate keys, the unknown member, the date dimension |
| 4 Fan-out and double counting | 2 | 3 | Joins that repeat rows, averages and distinct counts |
| 5 Changing dimensions | 2 | 3 | Type 1, type 2, open-ended dates |
| 6 Using and loading history | 2 | 4 | Point-in-time joins, daily loads, checking a history table |
| 7 Three kinds of fact table | 2 | 3 | Transactions, periodic and accumulating snapshots |
| 8 Conformed dimensions and bridges | 2 | 4 | Drilling across, many-to-many, weights |
| 9 One big table and a final build | 2 | 4 | When one wide table is fine, four design steps, final report |

## Where it sits in the learning path

1. The terminal: [learn_terminal](https://github.com/marks-mentorships/learn_terminal)
2. Git and GitHub: [learn_git_github](https://github.com/marks-mentorships/learn_git_github)
3. SQL
4. Python for data
5. Docker
6. The tool courses. **You are here.** This course needs only steps 1 to 3. [learn_snowflake](https://github.com/marks-mentorships/learn_snowflake) is a good next one: the same ideas on a cloud warehouse.
7. The capstone, where you build a whole pipeline

New to the big picture? The comic in learn-data shows how these pieces fit together, with the same homestay company.

## For contributors

`CLAUDE.md` is the authoring guide. `SPEC.md` is the design record: every item, the dataset and the checks.

## License

[MIT](LICENSE)
