# The feature flow

This is the one place that defines how `/devkit:feature` works: the lanes, the
spec, the review finding and the result lines. The agents and the skill carry
their own copy of the parts they need, since an agent cannot count on reading
this file. `tests/kit.sh` checks that those copies match this file, so they
cannot drift apart.

The blocks marked `<!-- devkit:... -->` are copied word for word. Change one
here, then change every copy, or the gate fails.

## The lanes

The lane decides how much of the flow a change gets, so small changes stay
cheap.

| Lane | For |
|---|---|
| Tiny | a typo, copy text, one small file |
| Normal | a feature or a bug fix |
| Risky | login, private data, sharing, payments, database changes |

Which steps each lane runs:

| Step | Tiny | Normal | Risky |
|---|---|---|---|
| Note the starting commit (the base) | yes | yes | yes |
| Debugger finds the cause, only for a bug | yes, but for a typo | yes | yes |
| Planner shows options, you pick one; not for a bug fix, nor when the ask says which way | | yes | yes |
| Planner writes the spec | | yes | yes |
| Trace check, when `docs/needs.md` is signed off | | yes | yes |
| Researcher, only when the spec hangs on an outside fact | | yes | yes |
| You approve the spec | | yes | yes |
| Tests first, then code | | yes | yes |
| Fast check, `scripts/check.sh --since <base>` | yes | while building | while building |
| Full check, `scripts/check.sh` | | yes | yes |
| Reviewer | | yes | yes |
| Security | | | yes |
| Try the change the way you will use it | yes | yes | yes |
| Critic, for a change users see, when the web app is running | | yes | yes |
| A landed bug the ask fixes goes into `docs/lessons.md` | yes | yes | yes |
| Your corrections and directions go into `docs/lessons.md` | yes | yes | yes |
| Every review finding, and each check the build missed, goes there too | | yes | yes |
| Short report, you accept | report only | yes | yes |

How the lane is picked, from the ask and the files it will touch. First,
risky:

<!-- devkit:risky-rule -->
```text
Risky: the work touches a path under "Risky paths" in the project's CLAUDE.md,
or it is about login, sessions, private data, sharing, payments or database
changes, listed or not. Private data going to an outside service or company
it did not go to before is risky too, even when the change looks like
plumbing, such as a fallback, a backup, a new provider or a new log sink.
```

Then tiny: a typo, copy text, or a small change in one file, with no new
logic and no risky path. Normal is everything else. A bug fix's test and its
entry in `docs/lessons.md` do not count as files here.

When unsure between two lanes, pick the higher one. The lane is checked again
once the spec is saved: if its "Files to touch" or "Risks" show a risky path
or a risky topic, the lane goes up to risky, and the builder says so in one
line. The lane never goes down. The user can override the
lane with `--lane tiny`, `--lane normal` or `--lane risky`. If a tiny change
turns out to need more than one file or any logic, stop and move it to normal.

## Finding the cause of a bug

For an ask to fix a bug, the `debugger` agent runs before the planner. It
reproduces the bug in a scratch copy, proves the cause, and returns a failing
test and the smallest fix as text. With no way to reproduce it, the run stops
and asks for the steps. It also runs once when the full check has failed 3
times in a row. The rules are in [debugging.md](debugging.md).

## A bug that got past review

Review is not the last place a bug shows up. When the ask is a fix for one
that had already landed, the run logs it, so the project learns from it too:

<!-- devkit:bug-lesson-rule -->
```text
A landed bug is a bug in code that was already pushed, merged or released.
An ask to fix one gets one entry for that bug in docs/lessons.md, in every
lane, with type bug. "found in" is "CI" when a CI run caught it,
"production" when it was found in live or released use, and "review" when a
person found it by reading the code. When the ask does not say, the user is
asked once. It is never guessed.
The fix starts with a test that fails because of the bug, and "Fix" in the
entry names that test. Only a typo or copy fix in the tiny lane may name none.
A bug that never landed gets no entry of this type. Neither does a typo in docs
or comments. A review finding from the same run still gets its own entry.
```

The user is asked together with the spec approval. The tiny lane has no spec,
so there it asks before its report.

The format of an entry, its types and what else is recorded are in
[learning.md](learning.md). `/devkit:learn` turns repeats into rules.

The trace rule below never stops a fix for a landed bug. "Serves" names the
need the broken feature serves, or reads `bug fix: <what is broken>` when there
is none. The user still approves the spec.

## Options before the spec

The planner first shows a plain, a simpler and a bolder way to build the ask,
or says in one line that only one way makes sense. You pick, and the spec plans
that pick. The rules and the format are in [options.md](options.md).

<!-- devkit:options-when -->
```text
Options come before the spec, in the normal and risky lanes. There are none for
a bug fix, landed or not, and none when the ask already says which way to build
it, so that only details are left to pick. When unsure, show them.
```

## The spec

The planner writes it, the main session saves it to
`docs/specs/<YYYY-MM-DD>-<slug>.md` in the project, and you approve it before
any code is written. Half a page. The slug is 2 to 5 lowercase words joined by
dashes, like `share-link-expiry`.

<!-- devkit:spec-format -->
```text
# Spec: <short title>

Goal: <one sentence>
Serves: <need id, its target number and roadmap item, like "N1, first-chat rate 40% to 70%, R2"; a guardrail; "bug fix: <what is broken>" for a landed bug with neither; "no trace"; or "not stated">
Measured by: <which events or counts show it worked; a fix may name the test that failed first>
Options: <"picked <kind>: <the way>; left out: <kind>: <the way>, ..."; "one way: <why>"; or "none: <why there were no options>">
Not in scope: <what this work leaves alone>
Checks (each is pass or fail):
  1. <one result a test can prove>
  2. <...>
Tests to write first:
  - <test file and name>: proves check <n>
Files to touch:
  - <path>: <why>
Risks: <risky paths touched and what could break, or "none">
Outside facts: <each fact about something outside this repo that the plan hangs on, as a question, at most 2; or "none">
Questions for you: <what the planner could not decide, or "none">
```

Limits, so a spec stays half a page and about this ask only:

<!-- devkit:spec-limits -->
```text
Size: at most 8 checks and at most 40 lines. If the ask needs more, it is
more than one feature: plan the first part and name the rest in "Not in scope".
A check is a result of this ask. A project rule from CLAUDE.md (style,
docstrings, file layout) is not a check: the reviewer holds every change to
those rules anyway.
One check can hold several examples of the same result.
```

Tests, so a green check means the behavior works:

<!-- devkit:spec-tests -->
```text
Every check has a test under "Tests to write first". A test runs the behavior
and looks at the result: it calls the code, runs the command, or builds and
reads the built output. It never searches source, config or build files for a
word: such a test passes while the behavior is broken.
A check no test can prove goes under "Questions for you" with the reason, and
the user decides. A check the user lets be proven by hand is reported as not
verified until someone has done it.
```

Rules for a spec:

- Every check is pass or fail, and a test can prove it. A check that cannot be
  tested is rewritten until it can, or goes under "Questions for you" as the
  test rules above say.
- "Serves" follows the trace rule below.
- "Risks" names every risky path from `CLAUDE.md` that the work touches.
- The planner asks in "Questions for you" instead of guessing.
- "Options" keeps the way that was picked and the ones left out, so that the
  need's number can be held against that choice later.
- "Outside facts" names what the plan hangs on outside the repo. Only then does
  the skill run the `researcher` agent in fact mode, before you approve the
  spec, and puts the answer and its link in that line. The rules and the cost
  cap are in [research.md](research.md).

## The trace check

Every normal or risky feature, but not a fix for a landed bug, traces to a need
and its number, as defined in [trace.md](trace.md):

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

How the builder applies it, after the spec is saved and before it asks for a
yes: when `docs/needs.md` is signed off and "Serves" names no open need and no
guardrail, and is no `bug fix:` line, it shows the spec and the two ways on,
and stops. A plain "yes" is not an override. Only after the owner's own words does it write the override
into "Serves", show that line, and ask for the yes to the spec.

A `bug fix:` line goes on to the normal spec approval. When the spec left out a
part of the ask as new behavior, the builder says so in one line. When the user
answers that the bug had not landed, the exemption is gone and the stop applies.

The reviewer then checks that the change ships with its measure:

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

And that a bug fix with no trace is only a fix:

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

## The review finding

The reviewer and the security agent both report findings in this format.

<!-- devkit:finding-format -->
```text
<LEVEL> <file>:<line>
Code: <that line of the file, copied; "hidden" when it holds a secret>
What is wrong: <one or two lines>
How it fails: <concrete steps or input, and what happens then>
Missing test: <yes or no>
```

`<LEVEL>` is one of three:

| Level | Meaning |
|---|---|
| `BLOCKER` | It breaks for a user, loses or leaks data, misses a spec check, a spec check has no test, a traced feature has no way to read its number, or a `bug fix:` change adds more than the fix. Must be fixed before you accept |
| `SHOULD FIX` | A real problem, but small or unlikely. Fix it now if it is cheap |
| `NOTE` | Worth knowing. No action needed |

<!-- devkit:level-rule -->
```text
The level comes from the harm, not from the spec. A bug in code the diff adds
or changes is a BLOCKER when it breaks for a user, or loses or leaks data,
even if the spec puts that code out of scope. "Not in scope" means: do not ask
for more features. It never makes a shipped bug smaller.
```

Rules for findings:

- Report a finding only when more than 80% sure it is real.
- No style opinions. Lint and type problems are the gate's job.
- Group similar findings into one, with every place on the first line:
  `BLOCKER src/a.py:10, src/b.py:22`.
- Blockers first, then should fix, then notes. A blank line between findings.
- `<file>:<line>` is the line in the file as it is now, not a line number
  inside the diff file. The review diff carries it on each line, like
  `L8 +    return x`, and "Code" copies the line, so a wrong number shows.
- With no findings, write the line `No findings.` instead.
- Plain text. No code fences around the findings or the last line.
- Write nothing else: no summary of what you checked, no headings. The
  answer is the findings (or `No findings.`) and then the last line.

## The result line

The last line of a review, so a script can grep it, in the style of the gate's
`check: RESULT` line. Nothing comes after it.

<!-- devkit:result-lines -->
```text
review: RESULT PASS
review: RESULT BLOCKED (<n> blockers)
security: RESULT PASS
security: RESULT BLOCKED (<n> blockers)
```

- `PASS` means no `BLOCKER`. Should fix and notes do not block.
- `<n>` is the number of `BLOCKER` findings. The word is always `blockers`,
  even for 1, so one pattern matches every case:
  `^(review|security): RESULT (PASS|BLOCKED \([0-9]+ blockers\))$`.

## Trying the change

Tests run on made-up data, so a change can pass them and still fail for you.
Before the critic and the report, the builder uses the change as you will:

<!-- devkit:try-rule -->
```text
Try the finished change the way the user will use it: the same page or command,
device, data and server, as far as this session can. For a bug fix, replay the
user's own complaint. Green tests, made-up data and a test page are not a try.
A try never sends, publishes, pays, deletes, changes live data, or uses a real
account or key without the user's yes. It installs nothing, and starts the app
only as the project's CLAUDE.md says. What this leaves out is not tried. Neither
is motion judged from stills, or sound that nobody heard.
The report's first line is one of these two, never both, as plain text:
Tried: <what was done, on what, and what was seen>
Built, not tried on: <what, and why>. To try it: <the one step for the user>
It is the second one when only a part was tried. Then the report never says
ready, done, works or fixed. A try that failed is a "Tried" line that says so.
```

A fault found this way is a blocker, and its fix is one of the 2 fix rounds.

## The critic

After the reviews pass and the change was tried, the `critic` agent uses the
running app as the user of the need that "Serves" names, and says whether it is
worth using. It never sees the spec, the diff or the code. Its verdict only
advises, unless the project's `CLAUDE.md` has the line `Critic: blocks`. It is skipped with one line for a
change that users do not see, a `bug fix:`, a spec with no need, a project with
no web app, and a project whose `CLAUDE.md` has no address for it. When the app
is not running, the critic finds that out and gives no verdict. The rules, the
verdicts and the format are in [critic.md](critic.md).

## Handing work to the reviewers

The reviewer and the security agent get only two paths, so they judge the
code and not the story of how it was written:

```text
Spec: /full/path/to/project/docs/specs/2026-12-12-share-link-expiry.md
Diff: /full/path/to/project/.git/devkit/review.diff
```

Both are full paths. The diff holds every change since the base, committed or
not, new files included. Untracked files that were already there at the start
(noted by `review-diff.sh --start`) and are still unchanged are left out, so
another session's files do not end up in the review; the report names them.
The main session saves it with `skills/feature/review-diff.sh <base>`, the
same script, so one permission rule allows both calls, to `$(git rev-parse --absolute-git-dir)/devkit/review.diff`. It is never
committed, and in a normal clone it sits inside the project, so the agents can
read it without a permission prompt.

## Limits

- Full check fails: fix and run again, at most 3 tries, then the debugger runs
  once and its fix gets one more try, then stop and report.
- Review blockers and faults the try finds: fix, run the full check and the
  review again, at most 2 rounds in all, then stop and report what is left.
- The gate is never weakened or edited to make it pass.
