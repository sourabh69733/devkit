#!/usr/bin/env bash
# evals/roadmap/setup.sh <dir> [plain | own-architecture | signed-off]:
# builds a scratch project for a by-hand trial of /devkit:roadmap or of the
# trace check in /devkit:feature. <dir> must not exist yet and must be
# outside any git repo, so a trial can never touch a real project.
#
#   plain             the base project: code, tests, feedback in
#                     docs/growth/pains.md, none of the four docs (default)
#   own-architecture  plain, plus a docs/architecture.md in its own shape
#   signed-off        plain, plus a signed-off vision, needs and roadmap
#
# The project: a tiny shopping list in Python, a filled-in scripts/check.sh
# (compileall and pytest), and one commit. Needs python3 with pytest.

kit_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd) || exit 1
here="$kit_root/evals/roadmap"
dir=${1:-}
kind=${2:-plain}
case "$kind" in
  plain | own-architecture | signed-off) ;;
  *)
    printf 'unknown kind: %s (plain, own-architecture or signed-off)\n' "$kind" >&2
    exit 2
    ;;
esac
[ -n "$dir" ] || {
  printf 'usage: evals/roadmap/setup.sh <new dir outside any git repo> [plain | own-architecture | signed-off]\n' >&2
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
cp -R "$here/base/." .
if [ "$kind" != plain ]; then
  cp -R "$here/$kind/." .
fi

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
