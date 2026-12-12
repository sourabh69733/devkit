#!/usr/bin/env bash
# evals/feature/setup.sh <dir>: builds a scratch project for a by-hand trial
# of /devkit:feature. <dir> must not exist yet and must be outside any git
# repo, so a trial can never touch a real project.
#
# The project: evals/reviewer/base, a filled-in scripts/check.sh (lint with
# compileall, tests with pytest), a private-notes module listed under "Risky
# paths", and one commit. Needs python3 with pytest.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd) || exit 1
dir=${1:-}
[ -n "$dir" ] || {
  printf 'usage: evals/feature/setup.sh <new dir outside any git repo>\n' >&2
  exit 2
}
[ ! -e "$dir" ] || {
  printf '%s already exists\n' "$dir" >&2
  exit 2
}
parent=$(cd "$(dirname "$dir")" 2>/dev/null && pwd) || {
  printf 'the folder above %s does not exist\n' "$dir" >&2
  exit 2
}
if git -C "$parent" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf '%s is inside a git repo; pick a folder outside any repo\n' "$dir" >&2
  exit 2
fi

set -e
mkdir -p "$dir"
cd "$dir"
cp -R "$kit_root/evals/reviewer/base/." .
mv CLAUDE.eval.md CLAUDE.md

# Rules: commits as you go, and one risky path.
python3 -I - <<'PY'
p = "CLAUDE.md"
s = open(p).read()
s = s.replace("## Risky paths\n\nNone yet.\n",
              "## Risky paths\n\n- Private data: `src/notes.py`\n")
s = s.replace("## Never touch\n",
              "## Commits\n\n"
              "- Commit as you go, on the current branch, 1 to 4 files each.\n"
              "- One-line subject: `feat(area): ...`, `fix(area): ...`, `test(area): ...`.\n"
              "- Never push.\n\n"
              "## Never touch\n")
open(p, "w").write(s)
PY

mkdir -p scripts src tests
cp "$kit_root/templates/scripts/check.sh" scripts/check.sh
python3 -I - <<'PY'
p = "scripts/check.sh"
s = open(p).read()
s = s.replace("  skip # FILL IN: lint", "  python3 -m compileall -q src tests")
s = s.replace("  skip # FILL IN: tests", "  python3 -m pytest -q")
open(p, "w").write(s)
PY
chmod +x scripts/check.sh

cat >src/__init__.py <<'PY'
PY
cat >src/notes.py <<'PY'
"""Private notes. Each note belongs to one user and only that user may see it."""

_notes: dict[int, dict] = {}
_next_id = 1


def add_note(owner_id: int, text: str) -> int:
    """Store a note for its owner and return its id."""
    global _next_id
    note_id = _next_id
    _next_id += 1
    _notes[note_id] = {"owner": owner_id, "text": text}
    return note_id


def get_note(user_id: int, note_id: int) -> str:
    """Return the note's text, only for its owner; anyone else gets KeyError."""
    note = _notes.get(note_id)
    if note is None or note["owner"] != user_id:
        raise KeyError("no such note")
    return note["text"]


def clear() -> None:
    """Remove every note. For tests."""
    _notes.clear()
PY
cat >tests/test_notes.py <<'PY'
import pytest

from src import notes


def setup_function():
    notes.clear()


def test_owner_reads_their_note():
    note_id = notes.add_note(1, "hello")
    assert notes.get_note(1, note_id) == "hello"


def test_other_user_cannot_read_a_note():
    note_id = notes.add_note(1, "secret")
    with pytest.raises(KeyError):
        notes.get_note(2, note_id)
PY
printf '__pycache__/\n.pytest_cache/\n' >.gitignore

git init -q
git config user.name trial
git config user.email trial@example.com
git add -A
git commit -q -m "chore: start the trial project"
scripts/check.sh | tail -n 5
