"""modeling-learn: Learn dimensional modeling."""

import shutil
from pathlib import Path

from learn_engine import Course, Hooks, run
from verifier.model import ModelVerifier

ROOT = Path(__file__).resolve().parent.parent


def clear_playground(course: Course, yes: bool) -> None:
    # Not the engine's playground=True: that is for seed/ folders. Here it only holds play.py's databases.
    if (course.root / "playground").exists():
        shutil.rmtree(course.root / "playground")


app = run(
    ROOT,
    name="modeling-learn",
    verifiers={"model": ModelVerifier},
    hooks=Hooks(reset_steps=[clear_playground]),
    reset_warning="It also deletes playground/, the databases that play.py made.",
    skip_note="Later exercises still work: every check starts from the course's own copy of the earlier tables.",
)

if __name__ == "__main__":
    app()
