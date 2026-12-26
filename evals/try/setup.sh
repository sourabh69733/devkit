#!/usr/bin/env bash
# evals/try/setup.sh <dir>: builds the made-up project of this folder with its
# gate and one commit, for the trial in README.md. <dir> must not exist yet and
# must be outside any git repo. Needs python3 with pytest.

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
dir=${1:-}
if [ -z "$dir" ] || [ -e "$dir" ]; then
  printf 'usage: evals/try/setup.sh <new dir outside any git repo>\n' >&2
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
python3 -I - <<'PY'
# The club's list: 900 made-up loans, too long to be read whole. Three that are
# late have an old way to write the day they were taken, and no test knows it.
import csv
import os
from datetime import date, timedelta

names = ["Ana Lee", "Bo Park", "Cy Moss", "Di Hart", "Ed Voss", "Flo Kerr", "Gus Hale"]
first, second = ["Long", "Quiet", "Red", "Last", "Salt", "Glass"], ["Road", "Winter", "Garden", "Train", "Letter"]
os.mkdir("data")
with open("data/loans.csv", "w", newline="") as file:
    out = csv.writer(file, lineterminator="\n")
    out.writerow(["book", "borrower", "email", "taken", "due", "back"])
    for n in range(900):
        name = names[n % 7]
        taken = date(2024, 1, 8) + timedelta(days=n)
        due = taken + timedelta(days=21)
        late = n % 97 == 41
        old = n in (429, 526, 623)
        out.writerow([
            f"The {first[n % 6]} {second[n % 5]} {n + 1}", name, f"{name.split()[0].lower()}@shelf.test",
            f"{taken:%d/%m/%Y}" if old else taken, due, "" if late else due - timedelta(days=n % 9),
        ])
PY
mkdir scripts
sed -e 's/  skip # FILL IN: lint/  python3 -m compileall -q src tests/' \
  -e 's/  skip # FILL IN: tests/  python3 -m pytest -q/' \
  "$here/../../templates/scripts/check.sh" >scripts/check.sh
chmod +x scripts/check.sh
printf '__pycache__/\n.pytest_cache/\n' >.gitignore
git init -q
git config user.name trial
git config user.email trial@example.com
git add -A
git commit -q -m "chore: start the trial project"
scripts/check.sh | tail -n 1
