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
