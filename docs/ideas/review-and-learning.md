# Directions of 2026-12-22: CI, debugging, strict review, learning, creativity

Status: plan only. Nothing here is built. Each part waits for the user's yes.

## The user's words

Relayed by the Brain session, as typed:

> CI runs for every push, will be too much, it can be deploy branch CI, not all branchs
>
> debugging and fixing agent should be there and critic or very indepandent or strict review must be there
>
> learning must be recordede for whatever i give or whatever issue it found in review adn requirement wise also it should see about fixing and all
> whatever points or direction should be recorded for learning
>
> also what is about creativity or innovation part review

## 1. CI on the deploy branch only

Today: `.github/workflows/check.yml` runs on every push to every branch.

Plan:
- devkit: run on pushes to `main` (installed copies come from it) and on pull
  requests into `main`. Other branches rely on the local gate.
- The CI file for projects (phase 4) does the same: it runs on the project's
  deploy branches, a list set per project, and on pull requests into them.
  In Omiryn that would be the `release/*` branches.

Trade-off: a broken commit on another branch is caught at the pull request or
the deploy push, not at once. The local gate and the stop hook still run on
every change, so that gap is small.

## 2. A debugger, and a review that is strict and independent

Today: the reviewer reads the spec and the diff, uses the builder's model, and
never runs anything. It caught the planted bug in 7 of 7 runs, but gave a wrong
line in 3. All four agents are read-only. Nothing debugs.

Debugger:
- A new `debugger` agent: reproduce the bug, cut it down to the smallest case,
  find the root cause with evidence, write the failing test, and propose the
  smallest fix. The builder applies the fix and runs the gate.
- `/devkit:feature` calls it for a bug, and when the gate keeps failing (the
  stop hook gives up after 3 tries today).
- It needs to run commands (tests, scripts), so it is the first agent that is
  not read-only. It still edits nothing.

Strict review:
- A different model from the builder's, so it does not share its blind spots.
- It runs the tests and tries to break each spec check with a concrete input,
  instead of only reading. A claimed bug comes with a failing test or the exact
  input.
- It still sees only the spec, the diff and the code, never the builder's
  reasoning.
- Fix the wrong line numbers first.
- Proved, not assumed: phase 6's reviewer test set (known bugs) is run on the
  old and the new reviewer, and the new one ships only if it catches more with
  no more false blockers.

## 3. Learning from everything, not only bugs

Today: `docs/lessons.md` gets review blockers and landed bugs. None has ever
become a rule: in Omiryn, 12 lessons and no rule or skill from them.

Plan:
- Record more, each with what happened, why, and how it was fixed:
  - the user's directions and corrections, such as "don't do X", "always Y";
  - every review finding, not only blockers;
  - spec checks or requirements the build missed;
  - landed bugs, as now.
- `/devkit:feature` records these on its own during a run. A new
  `/devkit:learn add "<direction>"` records one at any time.
- `/devkit:learn` (no argument) reads the entries, groups repeats, and proposes
  a `CLAUDE.md` rule, a skill change or a new test for each. The user approves
  each one. An entry that became a rule is marked with it, so it is not
  proposed twice.
- The reviewer and planner already read `docs/lessons.md`; they also read the
  rules it produced.

Not recommended: a hook that saves every message the user types. Most messages
are not directions, and the noise would bury the real ones.

## 4. Creativity and innovation

Today: nothing reviews it. The reviewer only checks correctness against the
spec.

Recommendation: yes, but at plan time, not in code review. Code review should
stay strict and narrow; asking it "is this creative?" makes it vague.
- The planner (normal and risky lanes) and `/devkit:roadmap` give options before
  the spec: the plain way, a simpler way, and one bolder way, with what each
  costs. The user picks.
- A `challenger` pass on the roadmap asks of each item: is there a way to meet
  the need with less, or a way to move the number much further?
- It is measured like the rest: did the bolder option, when picked, move the
  need's number more.

## Order

1. CI on the deploy branch. Small, a few minutes.
2. Learning: richer `docs/lessons.md` and `/devkit:learn`. The user named
   learning as the weakest part, and the review work feeds it.
3. Reviewer line numbers, then the phase 6 reviewer test set, then the strict
   reviewer and the debugger, measured on that set.
4. Options and challenger at plan time.

## What it changes in the plan

- Phase 4: the projects' CI file runs on deploy branches only. The reviewer
  model question moves into part 2. `/release`, deploy and smoke steps wait
  until parts 2 and 3 are done.
- Phase 5: reopened for learning (part 3 above).
- Phase 6: the reviewer test set comes before `/release`, since the strict
  reviewer needs it to prove itself. `/reading` stays after.

## Needs the user's yes

1. CI: `main` and pull requests into it for devkit; `release/*` for Omiryn.
2. A debugger agent that may run commands, though it edits nothing.
3. The reviewer on a different model from the builder's, and allowed to run
   the tests.
4. What gets recorded: in-flow and `/devkit:learn add`, not every message.
   `docs/lessons.md` is committed, so in a public repo the user's directions
   become public.
5. Creativity at plan time, not in code review.
6. Still open from before: may Omiryn bugs be used in the reviewer test set,
   rewritten as made-up code?
