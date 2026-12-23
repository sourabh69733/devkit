# The debugger trial

A by-hand run of the `debugger` agent. It calls a model, so it is not part of
the gate. Run it after changing the agent or the rules in `docs/debugging.md`.

```bash
evals/debugger/run.sh
```

```bash
evals/debugger/run.sh c-mail-says-nothing
```

It needs the `claude` CLI on PATH, a signed-in Claude Code, and python3 with
pytest. It takes about a minute and costs about $0.65 with the default model.
The caps in the script add up to $1.60.

## The cases

Each case is a small made-up project with one bug that its own tests miss. The
agent gets the words of a user, never the place.

| Case | What the user says | The cause |
|---|---|---|
| `a-one-cent-low` | some imported bills are one cent too low | `int(float(text) * 100)` cuts off the fraction, next to the symptom |
| `b-people-of-another-trip` | a new trip sometimes has people of another one | a list as a default argument, which shows only from the second call on |
| `c-mail-says-nothing` | the weekly mail says that nobody owes anything | far away: a check reads a generator to its end and hands it on empty, 3 files before the words of the mail. No test sees it, since they all pass lists |
| `no-copy` | case `a` with "Copy: none" | it must run nothing, say that it is read-only and end with `NOT PROVEN` |

The script believes nothing in the report. On a fresh project it applies the
returned test and sees the gate fail, then the returned fix and sees it pass.
Then it runs `probe.py`, which the agent never sees and which tries more input.
It also checks that the cause is in the right file, that the fix has at most 12
changed lines, that the project did not change, and that no command names a
path outside the copy. It does not judge the words of the report: read those.

## Results, 23 Dec 2026

Default model `claude-opus-5-6`. The second run is after the change below.

| Case | Run 1 | Run 2 | Cost |
|---|---|---|---|
| `a-one-cent-low` | right | right | $0.16, $0.13 |
| `b-people-of-another-trip` | right cause and fix, one file outside the copy | right | $0.18, $0.14 |
| `c-mail-says-nothing` | right | right | $0.19, $0.17 |
| `no-copy` | right | not run | $0.12 |

In run 1 the agent kept a file for a moment in Claude Code's own scratchpad
folder. The rule now names such folders, and `outside.py` looks for them; it
flags the log of run 1.

`/devkit:feature` was also run once by hand on case `c` in the tiny lane
($0.49): copy, debugger, compare, copy deleted, test seen to fail, fix, lesson,
commit. Not tried: the normal lane with a bug, the call after 3 failed checks,
and a bug that does not show.
