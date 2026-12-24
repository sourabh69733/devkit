"""Save the answers of evals/options/run.sh as text and check their shape.

score.py options|spec|challenge <answer.json>...

An answer has the right shape when it keeps to docs/options.md. This says
nothing about whether an option is any good. Exit code 1 when a shape is wrong
or a run gave no answer.
"""

import json
import re
import sys
from pathlib import Path

MOST_WORDS = 240  # a minute of reading; the planner is told 200


def faults(job: str, text: str) -> list[str]:
    """Return what is wrong with the shape of an answer."""
    if job == "spec":
        return [] if text.startswith("# Spec: ") else ["it does not start with the spec"]
    if job == "challenge":
        items = re.findall(r"^R\d+: ", text, re.M)
        found = [re.findall(rf"^{name}: (.*)", text, re.M) for name in ("Less", "Further", "Verdict")]
        wrong = [] if items and all(len(f) == len(items) for f in found) else ["an item lacks a line"]
        if not all(re.match(r"(keep|less|further)\b", v) for v in found[2]):
            wrong.append("a verdict is not keep, less or further")
        return wrong
    wrong = []
    if len(text.split()) > MOST_WORDS:
        wrong.append(f"{len(text.split())} words")
    kinds = re.findall(r"^\d\. (plain|simpler|bolder): ", text, re.M)
    one = re.search(r"^One way: ", text, re.M)
    if one and kinds:
        wrong.append("one way, and options too")
    if not one and (len(kinds) < 2 or len(set(kinds)) != len(kinds)):
        wrong.append(f"the options are {kinds}")
    if kinds and not re.search(r"^Recommended: \d, ", text, re.M):
        wrong.append("no recommendation")
    gives = re.search(r"^Gives what was asked: (.*)", text, re.M)
    best = re.search(r"^Recommended: (\d), (.*)", text, re.M)
    if kinds and not gives:
        wrong.append("it does not say which options give what was asked")
    elif best and best[1] not in re.findall(r"\d", gives[1]) and "does not give" not in best[2]:
        wrong.append("it recommends another way than the ask and does not say so")
    return wrong


def main() -> int:
    """Print one line for each answer, then the cost of all."""
    job, *files = sys.argv[1:]
    cost, bad = 0.0, 0
    for file in map(Path, files):
        try:
            run = json.loads(file.read_text())
            text = run["result"].strip()
        except (ValueError, KeyError):
            print(f"{file.stem}: no answer, see {file.with_suffix('.err')}")
            bad += 1
            continue
        file.with_suffix(".txt").write_text(text + "\n")
        cost += run["total_cost_usd"]
        wrong = ["it is an error"] if run["is_error"] else faults(job, text)
        bad += bool(wrong)
        seconds = run["duration_ms"] / 1000
        print(
            f"{file.stem}: {'; '.join(wrong) or 'right shape'}, "
            f"{len(text.split())} words, {seconds:.0f} s, ${run['total_cost_usd']:.3f}"
        )
    print(f"cost: ${cost:.2f}")
    return int(bad > 0)


if __name__ == "__main__":
    sys.exit(main())
