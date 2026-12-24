#!/usr/bin/env bash
# evals/options/setup.sh <dir> [bug]: builds the made-up project of this folder
# with its gate and one commit, for run.sh or for a by-hand trial. <dir> must
# not exist yet and must be outside any git repo, so a trial can never touch a
# real project. Needs python3 with pytest.
#
# With "bug" the commit also holds the bug of cases/d-bug.txt, which no test
# sees: the Monday mail stops after a member's first tool.

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
dir=${1:-}
kind=${2:-plain}
if [ -z "$dir" ] || [ -e "$dir" ]; then
  printf 'usage: evals/options/setup.sh <new dir outside any git repo> [bug]\n' >&2
  exit 2
fi
if git -C "$(dirname "$dir")" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf '%s is inside a git repo; pick a folder outside any repo\n' "$dir" >&2
  exit 2
fi

set -e
cp -R "$here/base" "$dir"
cd "$dir"
mv CLAUDE.eval.md CLAUDE.md
mkdir scripts
sed -e 's/  skip # FILL IN: lint/  python3 -m compileall -q src tests/' \
  -e 's/  skip # FILL IN: tests/  python3 -m pytest -q/' \
  "$here/../../templates/scripts/check.sh" >scripts/check.sh
chmod +x scripts/check.sh
printf '__pycache__/\n.pytest_cache/\n' >.gitignore
if [ "$kind" = bug ]; then
  python3 -I - <<'PY'
p = "src/weekly.py"
s = open(p).read()
line = "until {loan['due']:%d %b}.\")\n"
assert s.count(line) == 1
open(p, "w").write(s.replace(line, line + "            break\n"))
PY
fi
git init -q
git config user.name trial
git config user.email trial@example.com
git add -A
git commit -q -m "chore: start the trial project"
scripts/check.sh | tail -n 1
