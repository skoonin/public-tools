#!/usr/bin/env python3
"""Fail when a pipx script's inline dependencies disagree with requirements.txt.

Inline headers must pin the same version as requirements.txt. Dependabot bumps
edit only requirements.txt, so run with --fix to rewrite inline headers to the
requirements.txt pins.
"""

import json
import re
import sys
from pathlib import Path

PIPX_SHEBANG = "#!/usr/bin/env -S pipx run"
DEPENDENCIES_LINE = re.compile(r"^# dependencies = (\[.*\])$", re.MULTILINE)
PACKAGE_NAME = re.compile(r"^([A-Za-z0-9_.-]+)")


def package_name(spec: str) -> str:
    match = PACKAGE_NAME.match(spec)
    return match.group(1).lower() if match else spec.lower()


def main():
    fix = "--fix" in sys.argv[1:]
    repo_root = Path(__file__).resolve().parent.parent
    requirements_list = [
        line.split("#")[0].strip()
        for line in (repo_root / "requirements.txt").read_text().splitlines()
        if line.split("#")[0].strip()
    ]
    requirements = set(requirements_list)
    requirement_by_name = {package_name(spec): spec for spec in requirements_list}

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
        updated_dependencies = []
        changed = False
        for dependency in dependencies:
            if dependency in requirements:
                updated_dependencies.append(dependency)
                continue
            req_spec = requirement_by_name.get(package_name(dependency))
            if req_spec is not None:
                if fix:
                    updated_dependencies.append(req_spec)
                    changed = True
                else:
                    problems.append(
                        f"{name}: {dependency} differs from requirements.txt ({req_spec})"
                    )
            else:
                problems.append(f"{name}: {dependency} is not in requirements.txt")
                updated_dependencies.append(dependency)
        if changed:
            new_line = f"# dependencies = {json.dumps(updated_dependencies)}"
            new_text = DEPENDENCIES_LINE.sub(lambda _: new_line, text, count=1)
            script.write_text(new_text)

    for problem in problems:
        print(problem, file=sys.stderr)
    if problems:
        return 1
    print(f"{checked} pipx scripts match requirements.txt")
    return 0


if __name__ == "__main__":
    sys.exit(main())
