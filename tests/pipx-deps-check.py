#!/usr/bin/env python3
"""Fail when a pipx script's inline dependencies are missing from requirements.txt."""

import json
import re
import sys
from pathlib import Path

PIPX_SHEBANG = "#!/usr/bin/env -S pipx run"
DEPENDENCIES_LINE = re.compile(r"^# dependencies = (\[.*\])$", re.MULTILINE)


def main():
    repo_root = Path(__file__).resolve().parent.parent
    requirements = {
        line.split("#")[0].strip()
        for line in (repo_root / "requirements.txt").read_text().splitlines()
        if line.split("#")[0].strip()
    }

    problems = []
    checked = 0
    for script in sorted(repo_root.glob("*/*")):
        if script.parent.name.startswith(".") or not script.is_file():
            continue
        text = script.read_text(errors="ignore")
        if not text.startswith(PIPX_SHEBANG):
            continue
        checked += 1
        name = script.relative_to(repo_root)
        match = DEPENDENCIES_LINE.search(text)
        if not match:
            problems.append(f"{name}: no single-line '# dependencies = [...]' header")
            continue
        try:
            dependencies = json.loads(match.group(1))
        except json.JSONDecodeError:
            problems.append(
                f"{name}: dependencies must be a double-quoted list on one line"
            )
            continue
        for dependency in dependencies:
            if dependency not in requirements:
                problems.append(f"{name}: {dependency} is not in requirements.txt")

    for problem in problems:
        print(problem, file=sys.stderr)
    if problems:
        return 1
    print(f"{checked} pipx scripts match requirements.txt")
    return 0


if __name__ == "__main__":
    sys.exit(main())
