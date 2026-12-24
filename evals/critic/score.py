#!/usr/bin/env python3
"""Scores the answers of evals/critic/run.sh.

    evals/critic/score.py <out folder> <model> <first run> <last run> <case>...

Prints one line for each case: its label and what each run said. Then how often
the runs agree with the labels and with each other, what is wrong with the form
of an answer, and the cost. Writes each answer to a .txt next to its .jsonl:
the gate reads every .md, and a model may write a dash that it does not allow.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

VERDICTS = ("STANDS OUT", "POOR", "AVERAGE", "NO VALUE", "NOT FINISHED")
WEAK = ("AVERAGE", "NO VALUE")  # the two that can block
PARTS = ("What I did", "Does it remove the pain?", "Where this user would leave", "Is it average?", "What to do", "Notes")


def form(answer: str) -> list[str]:
    """Return what is wrong with the form of an answer."""
    wrong = [f'no part "{p}"' for p in PARTS if f"\n## {p}\n" not in answer]
    if not answer.startswith("# Critic: "):
        wrong.append("something before the title")
    if not re.search(r"^Compared with: guess\b", answer, re.M):
        wrong.append("the comparison is not marked as a guess")
    return wrong


def main() -> int:
    """Score every run and print the table."""
    out, model, first, last, *cases = sys.argv[1:]
    here = Path(__file__).parent
    right = side = total = same = pairs = 0
    cost = steps = 0.0
    notes = []
    for case in cases:
        label = (here / case / "label.txt").read_text().splitlines()[0]
        said = []
        for run in range(int(first), int(last) + 1):
            base = Path(out) / f"critic-{model}-{case}-{run}"
            answer = ""
            for line in base.with_name(base.name + ".jsonl").read_text().splitlines():
                event = json.loads(line)
                if event.get("type") == "result":
                    answer = event.get("result") or ""
                    cost += event.get("total_cost_usd", 0)
                    steps += event.get("num_turns", 0)
                for part in event.get("message", {}).get("content", []) if event.get("type") == "assistant" else []:
                    if part["type"] == "tool_use" and not part["name"].startswith("mcp__plugin_devkit_browser__"):
                        notes.append(f"{case} {run}: used {part['name']}")
            base.with_name(base.name + ".txt").write_text(answer + "\n")
            end = answer.strip().rpartition("\n")[2]
            verdict = end.removeprefix("critic: RESULT ") if end.startswith("critic: RESULT ") else ""
            said.append(verdict if verdict in VERDICTS else "no result line")
            notes += [f"{case} {run}: {w}" for w in form(answer)]
        right += said.count(label)
        side += sum(one in VERDICTS and (one in WEAK) == (label in WEAK) for one in said)
        total += len(said)
        for i, one in enumerate(said):
            for other in said[i + 1 :]:
                pairs += 1
                same += one == other
        mark = "ok   " if set(said) == {label} else "WRONG"
        print(f"{mark} {case:16} {label:13} said: {', '.join(said)}")
    print(f"\n{model}: {right} of {total} answers have the label, {side} block or pass as the label does", end="")
    print(f", {same} of {pairs} pairs of runs agree" if pairs else "")
    print(f"${cost:.2f} in all, ${cost / total:.3f} and {steps / total:.0f} turns an answer")
    for note in notes:
        print(f"form: {note}")
    return 0 if right == total and not notes else 1


if __name__ == "__main__":
    sys.exit(main())
