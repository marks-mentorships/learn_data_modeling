# Course card: Learn Dimensional Modeling

Dimensional modeling (star schemas) in SQL on DuckDB, for learners who already write `JOIN`, `GROUP BY` and `WITH`. The learner builds tables in one `.sql` file per exercise. The course runs the file in a new, empty database and checks the tables it builds.

- **Command:** `modeling-learn`, installed in the course's `.venv`. From your shell, run it as `.venv/bin/modeling-learn`. If `.venv` is missing, the learner has not installed the course yet: send them to "Start" in `README.md`.
- **Stages and place:** `.venv/bin/modeling-learn list`. `>>` marks the item the course is on. Its id is the first line of `progress.txt` after the warning (no file yet: the first item).
- **Files of an item:** exercise `exercises/stageN/<id>.sql`, with the task in the comments at the top. Hints `hints/stageN/<id>.md`. Lesson pages `lessons/stageN/*.md` (not the `.html`).
- **Check:** `.venv/bin/modeling-learn verify`. It checks only the item the course is on. It exits with 0 on a fail too: read the `PASS` and `FAIL` lines. A pass is saved in the learner's progress.
- **See the learner's tables:** first `.venv/bin/python play.py <id> </dev/null`. It builds `playground/<id>.duckdb` with the tables that the exercise starts from. Then `.venv/bin/duckdb -no-agent playground/<id>.duckdb -c ".read exercises/stageN/<id>.sql" -c "SELECT ..."`. The learner types `python play.py <id>` in their second terminal, then `.read exercises/stageN/<id>.sql` and a query in the shell that opens. If `play.py` says that the file is open in another window, ask the learner to type `.quit` there.
- **Must be running:** nothing. The check builds its own database in memory.
- **Move to another item:** the learner types `modeling-learn --go <number from list>` in the course terminal. Do not run it yourself: it opens the course screen. A jump is safe everywhere: each check starts from the course's own copy of the earlier tables.
- **Skill map:** the 10 stages from `list`, one line each.
- **Closed, never open:** `solutions/`, `SPEC.md`, `curriculum.yaml`, `tests/`, and the `answer` and `explanation` lines in `quiz/`.
- **Your eyes only, never show or reword:** `hints/` (Hint 3 gives nearly the whole answer) and the quiz prompts. Read prompts only with `grep "prompt:" quiz/stageN.yaml`, and change the numbers when you use one.
- **Open:** `README.md`, `GLOSSARY.md`, `lessons/`, `exercises/`, `originals/` (the untouched exercise files), `data/` (the app tables are created in `data/load.sql`), `play.py`, and `playground/` (made by `play.py`).
