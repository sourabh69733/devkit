# Directions of 2026-12-22: CI, debugging, strict review, learning, creativity, production, user value, research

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

Added the same day, after reading the first plan:

> production level also, user focused review also, like does it create enough value for end user, that indepandent review also we must have,
> also we should have some research agent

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

## 5. Production readiness

Today: nothing checks it. Across the projects the misses were not code bugs
but things needed to go live, found at the end: no mailbox or spend limit in
Omiryn, no hosting accounts in vote-better, no privacy page in ai-fact-check,
an unsigned trybendyfree build, LinkedIn's terms in talking-linkedin.

Plan: a `production` agent with one checklist, used twice.
- At roadmap time, before anything is built: what must exist to go live, as
  roadmap items with an owner. Accounts and hosting, domains and email, spend
  limits and cost per user, errors and logs someone sees, backups and
  rollback, privacy page and terms, the platform's own rules (app store
  signing, API terms, rate limits), and what only the user can do (sign up,
  pay, sign). This is the real fix: found at the start, not the end.
- At release (`/release`, phase 4): is each item there and working? A missing
  one blocks the release.
- It reads and searches only, plus the research agent for outside facts such
  as a platform's terms.
- First use: run it on the current projects, read-only, and list what each one
  is missing today.

## 6. Independent user value review

Today: nothing judges value. The reviewer checks the code against the spec;
nobody looks at the running product as a user would.

Plan: a `critic` agent that uses the running product, not the diff.
- It gets only the need from `docs/needs.md` (who, what pain, the number) and
  a way into the running app (the browser, or the simulator for mobile). It
  does not see the spec, the diff or the builder's notes.
- It goes through the main path as that user, and answers: does this remove
  the pain? What would make the user leave? Is it average?
- The bar is the user's: poor is acceptable, average is not. Average means it
  does what any other tool does, with nothing a user would tell a friend
  about. An `AVERAGE` verdict blocks like a blocker, and names what would
  make it stand out.
- A different model from the builder's, like the strict reviewer.
- Runs in the risky lane and for user-facing normal features, after the code
  review passes and before release. Proved on a few known good and known
  average screens before it can block.

One critic for value and "is it average", not two: both ask the same question
from the same seat, the user's, on the same input, the running product.
Production readiness stays separate: different input (accounts, settings,
terms), different time (roadmap and release), and a checklist, not a
judgement. The code reviewer stays separate too, so each one stays narrow and
strict.

## 7. Research agent

Today: research is done by hand in a session, like the Omiryn creator research.

Plan: a `researcher` agent that searches the web and reads sources, and
returns findings with a link for each claim. A claim with no source is marked
as a guess. It edits nothing.
- Idea and roadmap stage, from `/devkit:roadmap`: who the users are and what
  they use now, competitors and what they do well, prior art, and the bolder
  option for part 4.
- During build, from the planner or the production agent, only when the spec
  hangs on an outside fact: an API's limits or price, a library's state, a
  platform's terms, a legal rule for privacy or data.
- Not on every feature: most need no outside facts, and research costs time
  and money. Each run has a cost cap.

## The agents after this plan

Today 4: architect, planner, reviewer, security. New: debugger, production,
critic, researcher, so 8. The bolder option and the challenger in part 4
become a step in the planner and `/devkit:roadmap`, not a ninth agent.

## Order

1. CI on the deploy branch. Small, a few minutes.
2. Production readiness: the checklist and agent, then a read-only check of
   each current project. It moves ahead of the rest because it is where the
   real misses were.
3. Learning: richer `docs/lessons.md` and `/devkit:learn`.
4. Research agent. Production and the plan-time options use it.
5. Reviewer line numbers, then the phase 6 reviewer test set, then the strict
   reviewer and the debugger, measured on that set.
6. The user value critic. It needs the app running and a way to drive it, so
   it is the hardest to build and to test.
7. Options and challenger at plan time.

## What it changes in the plan

- Phase 3: `/devkit:roadmap` gains the research agent and the production
  checklist, so go-live items become roadmap items.
- Phase 4: the projects' CI file runs on deploy branches only. The reviewer
  model question moves into part 2. `/release` runs the production check and,
  for user-facing work, the critic; it waits until both exist.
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
6. Production readiness as one checklist, used at roadmap time and at
   release, where a missing item blocks the release.
7. A read-only production check of the current projects, as its first use.
8. One user value critic for value and "is it average", separate from the
   code reviewer and from production; on a different model; an `AVERAGE`
   verdict blocks.
9. A research agent that searches the web, at roadmap time and only when a
   spec hangs on an outside fact, with a cost cap per run.
10. The new order, with production second.
11. Still open from before: may Omiryn bugs be used in the reviewer test set,
    rewritten as made-up code?
