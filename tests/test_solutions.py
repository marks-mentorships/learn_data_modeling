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
