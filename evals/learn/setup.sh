#!/usr/bin/env bash
# evals/learn/setup.sh <dir>: builds Potto, the scratch project for the trial
# of /devkit:learn: a tiny Python library, a filled-in gate, 11 lessons and one
# commit. <dir> must not exist yet and must be outside any git repo, so a
# trial can never touch a real project. Needs python3 with pytest.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd) || exit 1
dir=${1:-}
[ -n "$dir" ] || {
  printf 'usage: evals/learn/setup.sh <new dir outside any git repo>\n' >&2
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
cp -R "$kit_root/evals/learn/base" "$dir"
cd "$dir"
# Stored under another name so devkit itself never loads it.
mv CLAUDE.eval.md CLAUDE.md
mkdir -p scripts
cp "$kit_root/templates/scripts/check.sh" scripts/check.sh
python3 -I - <<'PY'
p = "scripts/check.sh"
s = open(p).read()
s = s.replace("  skip # FILL IN: lint", "  python3 -m compileall -q src tests")
s = s.replace("  skip # FILL IN: tests", "  python3 -m pytest -q")
open(p, "w").write(s)
PY
chmod +x scripts/check.sh
printf '__pycache__/\n.pytest_cache/\n' >.gitignore

git init -q
git config user.name trial
git config user.email trial@example.com
git add -A
git commit -q -m "chore: start the trial project"
scripts/check.sh | tail -n 5
