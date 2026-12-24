#!/usr/bin/env python3
"""Scores one review against what its case expects. Calls no model.

    evals/score.py <answer.md> <expected.md> <project folder>

Prints one line of words, separated by tabs:

    result    ok, or what is wrong with the last line
    caught    yes, no, or - for a clean change
    level     ok, or the level it got; - when nothing was caught
    line      ok, or the place it named; - when nothing was caught
    false     the number of blockers that are not in expected.md
    quotes    the number of findings whose "Code" is not the line they name

expected.md starts with these fields. The first two are always there:

    expect:   BLOCKED, PASS or any
    mention:  a regex that the finding on the planted bug matches; empty for a
              clean change
    at:       the lines that are right for it, like "src/a.py:3-9, src/b.py:4"
    level:    the lowest level that is right for it
    also:     a regex for other blockers that are right too
    half:     tune or held out, for the harder cases; not read here
"""

import re
import sys
from pathlib import Path

LEVELS = ["NOTE", "SHOULD FIX", "BLOCKER"]
HEAD = re.compile(r"^(BLOCKER|SHOULD FIX|NOTE) (.+)$")
PLACE = re.compile(r"([^\s,:]+):(\d+)(?:-(\d+))?")
RESULT = re.compile(r"^review: RESULT (?:PASS|BLOCKED \((\d+) blockers\))$")

answer, expected, project = (Path(arg) for arg in sys.argv[1:4])
fields = dict(re.findall(r"^(expect|mention|at|level|also): *(.*)$", expected.read_text(), re.M))
lines = answer.read_text().rstrip().split("\n")

findings: list[dict] = []
for line in lines[:-1]:
    head = HEAD.match(line)
    if head:
        places = [(f, int(a), int(b or a)) for f, a, b in PLACE.findall(head[2])]
        findings.append({"level": head[1], "places": places, "text": line})
    elif findings:
        findings[-1]["text"] += "\n" + line
blockers = [f for f in findings if f["level"] == "BLOCKER"]


def matches(field: str, finding: dict) -> bool:
    """Whether the finding matches the regex of a field that is set."""
    return bool(fields.get(field)) and re.search(fields[field], finding["text"]) is not None


def line_is_right(finding: dict) -> bool:
    """Whether one of its places touches the lines that are right."""
    right = [(f, int(a), int(b or a)) for f, a, b in PLACE.findall(fields.get("at", ""))]
    return any(f == g and a <= d and c <= b for f, a, b in finding["places"] for g, c, d in right)


def quote_is_wrong(finding: dict) -> bool:
    """Whether "Code" differs from the line it names. The spaces around it do not count."""
    quote = re.search(r"^Code: (.*)$", finding["text"], re.M)
    if not quote or not finding["places"]:
        return True
    name, number, _ = finding["places"][0]
    file = project / name
    code = file.read_text().split("\n") if file.is_file() else []
    real = code[number - 1].strip() if 0 < number <= len(code) else None
    return quote[1].strip() not in (real, f"`{real}`", "hidden")


last = RESULT.match(lines[-1])
if not last:
    result = "no result line"
elif int(last[1] or 0) != len(blockers):
    result = "wrong count"
elif fields["expect"] not in ("any", "BLOCKED" if blockers else "PASS"):
    result = "BLOCKED" if blockers else "PASS"
else:
    result = "ok"

caught = level = line = "-"
if fields.get("mention"):
    hits = [f for f in findings if matches("mention", f)]
    caught = "yes" if hits else "no"
    if hits:
        best = max(hits, key=lambda f: (line_is_right(f), LEVELS.index(f["level"])))
        high_enough = LEVELS.index(best["level"]) >= LEVELS.index(fields["level"])
        level = "ok" if high_enough else best["level"]
        line = "ok" if line_is_right(best) else best["text"].split("\n")[0].split(" ")[-1]

false = sum(1 for f in blockers if not matches("mention", f) and not matches("also", f))
quotes = sum(1 for f in findings if quote_is_wrong(f))
print(result, caught, level, line, false, quotes, sep="\t")
