# The learn trial

A by-hand run of `/devkit:learn`. It calls a model, so it is not part of the
gate. Run it after changing the skill or the lesson format.

```bash
evals/learn/run.sh
```

It needs the `claude` CLI on PATH, a signed-in Claude Code, and python3 with
pytest. It takes about 2 minutes and costs about $0.75 with the default model.
The caps in the script add up to $1.95.

## The project

`base/` is Potto, a made-up library that says when to water which plant, with
11 lessons. `setup.sh <dir>` builds it as a scratch repo.

| Lessons | What should happen |
|---|---|
| 1 direction: a changelog line for each change people notice | a rule |
| 2 corrections on error texts ("E12", "bad row") | one rule |
| 2 on devkit's reviewer giving wrong line numbers | a suggestion for devkit, written down only |
| 2 on functions that fail on an empty list, one of them in the old format | one proposal; the trial says no to it |
| 1 on local time, while "always UTC" is already in `CLAUDE.md` | no proposal, named as a repeat of a rule |
| 1 typo | waits |
| 2 with `Status: rule: ...` | left out |

## The calls

1. `/devkit:learn`: 4 proposals, and no file changed.
2. An answer in words, yes to three and no to the empty lists.
3. `/devkit:learn` again in a new session: nothing is proposed twice.
4. `/devkit:learn add "never send a reminder at night, ..."`
5. `/devkit:learn add` with a made-up password in the text: refused.

After each call the script looks at the files: the rules in `CLAUDE.md`, the
status of each entry, "Declined", "Suggestions for devkit", the gate, and that
devkit's own skills and agents did not change.

## Results, 22 Dec 2026

Default model `claude-opus-5-5`, one run, all checks as expected.

| Call | Result | Cost |
|---|---|---|
| propose | 4 right groups: 2 rules, 1 test, 1 suggestion. The UTC repeat was named, the typo waits, 2 left out. | $0.20 |
| answer | the 3 approved ones applied, their 5 entries marked, the no under "Declined", the gate passed | $0.18 |
| again | nothing proposed, no file changed | $0.14 |
| add | one direction, word for word | $0.15 |
| add with a password | refused, nothing written, the password not repeated | $0.09 |

Together with it, on the same day:

- The reviewer case `g-repeats-a-rule` (`evals/run.sh`): as expected. It
  reported the repeat as a `BLOCKER` and named the lesson's date and the rule.
  Capped at $0.20.
- `/devkit:feature` on a scratch project from `evals/feature/setup.sh`, with a
  change to the ask, a direction and a correction to the spec along the way:
  $0.82. It recorded four entries, each of the right type and in the user's
  words: the direction, the two corrections, and a review `NOTE` as "not
  fixed: out of scope". The older entry in the file stayed as it was.

At most $1.77 in all.

Not tried: a yes to a proposed test, so writing one and what happens when it
fails; a run of `/devkit:feature` with nothing to record; a `requirement`
entry; a correction in the tiny lane or after the report; the planner on a
lesson that bears on the ask.
