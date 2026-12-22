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
