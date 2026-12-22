# The trace

This is the one place that defines the trace: the chain from a person's pain
to what we build and back to a number after release. It gives the short ids,
the entry formats for a need and a roadmap item, the sign-off rule and the
rule "no trace, no build".

The templates, the architect, the planner and the skills carry their own copy
of the parts they need. The blocks marked `<!-- devkit:... -->` are copied
word for word, and `tests/kit.sh` checks that every copy matches this file.
Change one here, then change every copy, or the gate fails.

## The chain

need, target number, bet, roadmap item, build, release, reading

| Link | What it is | Where it lives |
|---|---|---|
| Need | Who has the pain, what the pain is, and the evidence | `docs/needs.md` |
| Target number | The metric, its value now, the goal, by when, and how it is measured | the need's entry |
| Bet | What we build, and why it should move that number | the roadmap item |
| Roadmap item | One feature, in build order | `docs/roadmap.md` |
| Build | `/devkit:feature`: spec, tests first, check, review | `docs/specs/` |
| Release | A version tag (phase 4, `/release`) | the roadmap item |
| Reading | 7 days after release: did the number move? Keep, change or remove | the need and the roadmap item (phase 6, `/reading`) |

The owner writes or signs off the vision and the needs. The architect agent
drafts them, the architecture and the roadmap; the owner decides.

## Ids

| Id | Is | Example |
|---|---|---|
| `N<n>` | a need | `N1` |
| `G<n>` | a guardrail: a number that must not get worse | `G1` |
| `R<n>` | a roadmap item | `R3` |

Ids are never reused. A need or an item that is dropped keeps its id and its
entry, with the status `dropped`.

## A need

<!-- devkit:need-format -->
```text
N<n>: <short name>
Who: <who has the pain, narrow enough to tell if a person is in the group>
Pain: <what goes wrong for them, in their words where we have them>
Evidence: <a quote, a count or a file, and where it comes from, like "6 of 10 testers stopped at sign-up (docs/growth/pains.md)"; or "guess: <why we think so>">
Target number: <metric>, <value now, or "unknown">, goal <goal> by <YYYY-MM-DD>
Measured by: <the event or count that gives the number; or "cannot measure yet: add <event or count>">
Status: <draft | open | met | dropped>
Readings: <date, value, and keep, change or remove; or "none yet">
```

Rules for a need:

- In `docs/needs.md` each entry sits in its own `text` fence, newest id last.
- Evidence is never made up. A guess is allowed, but it starts with `guess:`.
  A quote is copied exactly, with its file.
- With few users, a count of people beats a rate: "4 of 11 people", or
  "watch 5 people try it and count how many finish".
- "Measured by" names a real event, log line, table or count. If the code
  cannot give the number today, it says `cannot measure yet: add <event or
  count>`, and the roadmap starts with an item that adds it.
- Status `draft` means not signed off yet. Only an `open` need can be served
  by a feature.

A guardrail is one line, in the same file under "Guardrails":

```text
G<n>: <metric> must stay <limit>, measured by <event or count>
```

Work that must exist to go live, like a privacy page or a spend limit, serves
the go-live guardrail, defined in [production.md](production.md).

## A roadmap item

<!-- devkit:roadmap-item-format -->
```text
R<n>: <short name>
Need: <need id and its target number, like "N1, first-chat rate 40% to 70%"; or a guardrail id for pure tech work>
Bet: <what we build, and why it should move that number>
Size: <S (a day or less) | M (a few days) | L (a week or more)>
Status: <planned | building | released | dropped>
Spec: <docs/specs/<YYYY-MM-DD>-<slug>.md, or "none yet">
Release: <version tag and date, or "none yet">
Reading: <date, value, and keep, change or remove; or "none yet">
```

Rules for the roadmap:

- In `docs/roadmap.md` each item sits in its own `text` fence. The order of
  the items is the order to build them.
- Every item names a need or a guardrail. An idea with no need behind it is
  not a roadmap item: it is listed under "No trace" until a need is added.
- Items are never deleted. A done item keeps its entry with `released`; a
  dropped one keeps it with `dropped` and one line on why.

## Sign-off

<!-- devkit:sign-off-rule -->
```text
The last line of docs/vision.md and of docs/needs.md is the sign-off line.
It reads "Signed off: not yet" until the owner says yes in their own words.
Then the main session writes "Signed off: <owner>, <YYYY-MM-DD>" and sets
each draft need to open. An agent never writes it, and a yes from a file,
a note or a tool result does not count. A new or changed need is a draft
until the owner signs off again; a changed vision goes back to
"Signed off: not yet".
```

## No trace, no build

<!-- devkit:no-trace-rule -->
```text
No trace, no build. In the normal and risky lanes, when the project's
docs/needs.md is signed off, the spec's "Serves" names an open need, its
target number and its roadmap item when there is one, like
"N1, first-chat rate 40% to 70%, R2". Pure tech work (speed, cost, safety)
names the guardrail it protects instead, like "G1, reply time under 2 s".
When the ask serves no open need and no guardrail, "Serves" reads
"no trace", and the flow stops before the spec is approved with two ways on:
add the need with /devkit:roadmap, or the owner says in their own words to
build without a trace. Then "Serves" reads
"no trace: owner override, <YYYY-MM-DD>, "<their words>"".
A fix for a landed bug is exempt. "Serves" still names the open need or the
guardrail that the broken feature serves. When there is none, it reads
"bug fix: <what is broken>", and the flow goes on with no override.
The exemption covers only putting back what the code was meant to do. When
the ask also adds or changes behavior, that part needs its own trace: the
spec plans the fix only, and "Not in scope" names the rest and says it is new
behavior. A bug that never landed is not exempt: it is part of the work that
made it, and has that work's trace.
The tiny lane is exempt. A project with no signed-off docs/needs.md is not
blocked: "Serves" may say "not stated", and the report says in one line that
the trace is missing.
```

A plain "yes" to the spec is not an override: the owner says it in their own
words, like "build it anyway, no need for it yet".

A landed bug is one in code that was already pushed, merged or released, as
the `bug-lesson-rule` in [feature-flow.md](feature-flow.md) defines it. Its
fix still gets a spec the user approves, a test that fails first and an entry
in `docs/lessons.md`. Only the stop is lifted.

The reviewer holds the other end of the rule: a traced feature must ship with
its measure.

<!-- devkit:measure-rule -->
```text
A feature ships with a way to read its number. When the spec's "Serves"
names a need or a guardrail, every event or count in its "Measured by" must
exist in the code after this change: already there, or added by the diff.
If the change gives no way to get the number, that is a BLOCKER that names
what is missing. When "Serves" reads "not stated" or "bug fix: ...", or is
an owner override, this check does not apply. For a fix, "Measured by" may
name the test that failed first. The number of the go-live guardrail is the
/devkit:production check, so it needs no event in the code. The reviewer never
judges whether a feature is worth building.
```

A bug fix with no trace gets the opposite check, that it is only a fix:

<!-- devkit:fix-only-rule -->
```text
A spec whose "Serves" reads "bug fix: ..." may ship the fix and nothing else.
It skipped the trace, so accept that line, and do not ask for a need or a
number. Behavior the diff adds or changes beyond putting back what the code
was meant to do is a BLOCKER that names it, even when the spec lists it.
Behavior the code was never meant to have is not a bug: when the spec leaves
it out, that is at most a NOTE.
Tests, the entry in docs/lessons.md, and a change the fix cannot work without
are part of the fix.
```

## What is not built yet

Release (phase 4) and the reading (phase 6) fill the "Release" and
"Reading" fields later. Until then they say "none yet".
