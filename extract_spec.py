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
