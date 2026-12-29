# Plan

A short summary of `docs/plan.html`, the full plan with diagrams, published at
https://claude.ai/artifact/2qAjNDySQgDmi69Tot7nzr. If the two differ,
`plan.html` wins.

## Status

Updated 2026-12-25.

- Phase 1, kit side: done. Plugin skeleton, the three project templates and
  the gate contract ([gate-contract.md](gate-contract.md)).
- Phase 1, Omiryn side: its three files are in place but not committed. Its
  full check passes (the older problems were fixed on 12 Dec 2026).
- Phase 2, kit side: done (version 0.2.0). The formats in
  [feature-flow.md](feature-flow.md); the read-only planner, reviewer and
  security agents; `/devkit:feature` with the three lanes; model-free tests in
  the gate; and a first reviewer trial in `evals/` (3 of 3 cases as expected).
- Phase 2, real test: done on 13 Dec 2026. Two real Omiryn features went
  through the flow and were accepted. A planted bug was caught in the scratch
  trial and in the reviewer evals. The real test found 7 flaws in the kit,
  fixed in version 0.2.1:
  - agents run in the foreground, and their answers are never made up;
  - the lane is checked again after the spec, and only ever raised; private
    data going to a new outside company is risky;
  - every check has a test, or a question for you; checks proven by hand are
    reported as not verified;
  - a planned test runs the behavior, never searches config text;
  - the reviewer reads every place that sets a changed setting (new eval
    case, 4 of 4 as expected);
  - the permission rules that match a test command are written down, with
    `scripts/check.sh --since <base>` as the fallback;
  - the review diff leaves out untracked files that were there at the start.
- Phase 3, kit side: done (version 0.3.0). The trace in
  [trace.md](trace.md); templates for the vision, needs, architecture and
  roadmap; the read-only architect agent; `/devkit:roadmap`, which stops for
  your sign-off and checks what the code can measure; and "no trace, no
  build" in `/devkit:feature`. Model-free tests in the gate, and by-hand
  trials in `evals/roadmap/`.
- Phase 3, real test: not done. Every Omiryn roadmap item must trace to a
  need with a target number, and you sign off the vision and the needs.
- Phase 5: done on the kit side. The guard hook and the
  stop hook (version 0.5.0), `tests/hooks.sh` in the gate, and a real trial in
  `evals/hooks/` that met both exit rules: an edit to `.env` was blocked, and a
  failing fast check kept the agent working. The lessons loop in
  `/devkit:feature` covers review blockers and, from version 0.6.0, bugs found in CI
  or production, with a trial in `evals/feature/`.
- Phase 4: started. `.github/workflows/check.yml` runs devkit's own gate on
  Linux on pushes to `main` and on pull requests into it, without the plugin
  check, since the `claude` CLI is not installed there. It passes on GitHub on
  a push, with `shellcheck`; a pull request run is not tried yet. The CI file
  for projects is built, `templates/.github/workflows/check.yml`: it runs on
  their deploy branches and on pull requests into them, and is not tried on
  GitHub yet. Still to do: `/release`, and the deploy and smoke steps.
- Production readiness, added on 2026-12-22: built, not used on a real project
  yet. One checklist in [production.md](production.md), the read-only
  `production` agent, a go-live step in `/devkit:roadmap`, and
  `/devkit:production`. Trials in `evals/production/`. `/release` will run the
  same check and stop on a missing item.
- Learning, added on 2026-12-22: built, not used on a real project yet.
  `/devkit:feature` records corrections, directions, every review finding and
  what the build missed; `/devkit:learn` turns repeats into rules you approve.
  Defined in [learning.md](learning.md), with a trial in `evals/learn/`.
- Research, added on 2026-12-22: built, not used on a real project yet. The
  `researcher` agent looks up outside facts, with a link for each claim and a
  cap on lookups, for `/devkit:research`, `/devkit:roadmap`, `/devkit:feature`
  and `/devkit:production`. Defined in [research.md](research.md), with a trial
  in `evals/research/`.
- Debugger, added on 2026-12-23: built, not used on a real project yet. It
  finds the cause of a bug in a scratch copy and returns a failing test and the
  smallest fix. `/devkit:feature` runs it for a bug, and when the full check
  has failed 3 times. Defined in [debugging.md](debugging.md), with a trial in
  `evals/debugger/`.
- Critic, added on 2026-12-24: built, not used on a real project yet. It uses a
  running web app as its user and says if it is worth using, for
  `/devkit:critic` and `/devkit:feature`. Its verdict only advises. Defined in
  [critic.md](critic.md), with a trial in `evals/critic/`.
- Options and the challenge, added on 2026-12-25: built, not used on a real
  project yet. Before the spec, the planner shows a plain, a simpler and a
  bolder way, and you pick. In `/devkit:roadmap` a fresh architect challenges
  each item before your yes. Defined in [options.md](options.md), with a trial
  in `evals/options/`. That a bolder pick moves a number more is not proven.
- Phase 6: the reviewer test is done, with 20 known bugs and 20 caught. The rest
  is not started.

## Goal

Better code, shipped faster, with safe production releases. Everyone has the
same models. The edge is the setup around them: every feature tied to a real
need and a number, clear rules, a gate nobody can skip, a reviewer that did not
write the code, and a habit of turning each mistake into a rule.

## The trace

Each feature can be followed from the person it is for to the result after release:

need, target number, bet, roadmap item, build, release, reading

- Need: who, and what pain. Written in `docs/needs.md`.
- Target number: now and goal.
- Bet and roadmap item: what we build, in `docs/roadmap.md`.
- Build and release: the feature flow below, ending in a version tag.
- Reading: 7 days after release, did the number move? Keep, change or remove,
  written next to the need. With few users, watch 5 people try it instead.

Rule: no trace, no build. A normal or risky feature names its need and target
number. Pure tech work names the guardrail it protects. Tiny changes are exempt,
and so is a fix for a bug that already landed, as long as it is only the fix.
A feature with no way to measure it is a review blocker.

## The shape

Shared, in devkit (a Claude Code plugin, with its own version tags):

- 8 agents: architect, critic, debugger, planner, production, researcher,
  reviewer, security
- 8 commands: `/roadmap`, `/feature`, `/production`, `/learn`, `/research`,
  `/critic`, `/release`, `/reading`
- 2 hooks: block edits to protected files, fast check on stop
- Templates for the project files

Owned by each project:

- `CLAUDE.md`: rules, under 100 lines
- `scripts/check.sh`: the one gate, pass or fail
- `docs/lessons.md`: past mistakes, and what you asked for
- `docs/vision.md`, `docs/needs.md`, `docs/architecture.md`, `docs/roadmap.md`
  (from phase 3)
- `docs/production.md`: what is missing to go live, and what the owner confirmed
- `docs/research/`: what was looked up outside, with links and dates
- Optional: `scripts/deploy.sh` and `scripts/smoke.sh`, used by `/release`

The kit knows nothing about a project's language. It only assumes
`scripts/check.sh` exists and answers pass or fail.

## The gate

| Mode | Runs | Time target | Called by |
|---|---|---|---|
| `check.sh --fast` | lint, types, tests for the changed areas | under 1 minute | you while working; the stop hook, with `--since` |
| `check.sh` | lint, types, all tests, all builds | under 10 minutes | `/feature`, `/release`, CI |

Exit 0 is pass. The last lines show one row per stage. Full rules:
[gate-contract.md](gate-contract.md).

## The feature flow

Ask, planner shows ways to build it, you pick one, planner writes the spec, you
approve it, build (tests first), full check, review by 2 fresh agents (reviewer
and security), you accept. You decide which way, what gets built and whether it
is good enough. A bug fix, or an ask that says which way, has no options. Review blockers get at most 2
fix rounds. Your corrections and every finding are logged in
`docs/lessons.md`.

Three lanes keep small changes cheap:

| Lane | For | What it gets |
|---|---|---|
| Tiny | a typo, copy text, one small file | fast check only; for a landed bug, also a test first and a lesson |
| Normal | a feature or a bug fix | options you pick from, spec you approve, tests first, fast and full check, reviewer; the critic, for a change users see in a web app that is running |
| Risky | login, private data, sharing, payments, database changes | all of normal, plus the security agent |

No agent has an edit tool. Only the debugger has a shell, for a scratch copy of
the project, and only the researcher has web tools. The critic has a test
browser and nothing else, so it cannot read the code. The main session is the
builder and writes agent drafts to disk. Two writers never touch the same files.

## Guards

Two hooks that do not depend on the agent remembering a rule:

- An edit to a protected file (`.env`, secrets) is blocked, with the reason.
  Writes made through the shell are not covered.
- When the agent says it is done, the fast check runs if files changed. On
  fail the agent keeps fixing, up to 3 tries, then the turn ends and reports it.

## Release

`/release`: clean main, full check, the production check with nothing missing, version and changelog from `feat(area):`
and `fix(area):` commits, you confirm, tag (like `v0.2.0`), `deploy.sh`,
`smoke.sh`. If the check fails nothing ships. If the smoke test fails, deploy
the previous tag. Pushing to GitHub and saying yes to the deploy stay with you.

## The lessons loop

`/devkit:feature` logs into `docs/lessons.md` what you correct, what you want
from now on, every review finding, what the build missed, and the bug itself
when the ask is a fix for one that had already landed.
`/devkit:learn add "<direction>"` logs one thing from you at any time.

`/devkit:learn` groups the open lessons and proposes a test or a one-line rule
in `CLAUDE.md` for each group. A lesson true for every project becomes a
written suggestion for the kit. You approve each one, and its entries then say
where the rule lives. The planner and the reviewer follow both.

## How we know it works

- Product: the target number per need, adoption, return.
- Guardrails: errors, speed, cost per use. Must not get worse.
- Engineering: first-try pass rate, escape rate, time from ask to accepted,
  releases per week, rollbacks, and the reviewer test (it must catch 8 of 10
  known bugs from our own history).

## Build order

| Phase | What gets built | Leave when |
|---|---|---|
| 1. Base | Plugin skeleton, templates, gate contract. Omiryn gets its own three files | Omiryn's full check passes on main with one command |
| 2. Feature flow | planner, reviewer, security; `/feature` with the three lanes; spec and finding formats | Two real Omiryn features go through the flow, and the reviewer catches a planted bug |
| 3. Need to roadmap | Vision, needs, architecture and roadmap templates; the architect agent and `/roadmap`; the "no trace, no build" rule; a check of what Omiryn can measure | Every Omiryn roadmap item traces to a need with a target number, and you signed off the vision and needs |
| 4. Release | `/release`; deploy and smoke steps; a CI file that runs the gate | Omiryn is tagged `v0.2.0` through `/release` and CI is green |
| 5. Guard and learn | Guard hook; stop hook with the fast check; lessons loop in `/feature` | An edit to `.env` is blocked, and a failing fast check keeps the agent working |
| 6. Measure and tune | `/reading`; the reviewer test set; all three kinds of numbers recorded | One released feature has a reading with a keep, change or remove decision, and the reviewer catches 8 of 10 known bugs |

Phase 1 comes first because every later part calls the gate. Each phase is
usable alone.

## Main risks

Slow checks get skipped (fast mode). Noisy reviews (80% rule, 3 levels, 2
rounds). Token cost (three lanes). Growing rule files (`CLAUDE.md` under 100
lines, lessons become tests). A looping stop hook (3 tries). Thin tests (tests
listed before code). A wrong product idea is reduced, not removed: the trace
and the reading show whether the number moved.

## Your calls

Suggested answers are in `plan.html`, section 11: when you approve a spec,
which Omiryn branch gets its files, CI with GitHub Actions, which model
reviews, who writes the vision and needs, and whether the name devkit is fine.
Decided on 2026-12-12: the need-to-roadmap phase stays phase 3.

## Where the ideas come from

The loop, the read-only planner, the fresh reviewer and the hooks come from the
open-source ECC kit (https://github.com/affaan-m/ECC). The trace, the gate, the
release flow, the lanes and the measures are our own. Skipped from ECC: its
hundreds of skills, its automatic learning system, and agent teams with many
writers.
