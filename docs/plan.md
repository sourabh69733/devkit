# Plan

Written 2026-12-11. Nothing is built yet.

The full plan with diagrams is `docs/plan.html`, published at
https://claude.ai/artifact/2qAjNDySQgDmi69Tot7nzr. It has 6 phases, starts from the
need-to-build trace, and is the current version. This file is the short early summary.

## Goal

Better code, shipped faster, with production releases that are safe.
Everyone has AI. The edge is the setup around it: written rules, a gate nobody
can skip, an independent reviewer, and a loop that turns mistakes into rules.

## Where the idea comes from

Partly from ECC (https://github.com/affaan-m/ECC), a large kit for Claude Code
with 72 agents and 328 skills.

Taken from ECC:

- The loop: plan, tests first, build, review, verify, learn
- A read-only planner and a reviewer with fresh context
- Hooks that guard actions and run checks by themselves
- Rules kept in files that every session loads

Ours, not from ECC:

- One `check.sh` gate used the same way locally, in hooks and in CI
- A one-command release with version tags and a changelog
- A plain `docs/lessons.md` in place of ECC's automatic "instinct" system
- Size: 3 agents and 2 commands

Skipped from ECC: the hundreds of skills, the instinct system, agent teams
with many writers, adapters for other tools.

## Steps

| Step | What gets built | Done when |
|---|---|---|
| 1. Base | Plugin skeleton. Templates for `CLAUDE.md`, `scripts/check.sh` and `docs/lessons.md`. The `check.sh` contract written down | A project can copy the templates and one command says pass or fail |
| 2. Agents | `planner`, `reviewer`, `security`. A `/feature` command that runs spec, build, check, review in order | A feature goes through the full flow with one command |
| 3. Release | `/release`: check, version bump, changelog from `feat(area):` commits, tag like `v0.2.0`, deploy script, smoke test. A CI file that runs the same `check.sh` | A release is one command and every release has a tag to roll back to |
| 4. Guard and learn | Hooks: format on edit, block `.env` edits, fast check on stop. The lessons loop | Mistakes cannot repeat silently |

Step 1 comes first because the agents, the release and the hooks all call
`check.sh`.

## First project to use it

Omiryn (`/Users/sourabh/nexus/work/p1/omiryn`).

Its state on 2026-12-10: no repo `CLAUDE.md`, no CI, no version tags, checks
spread over about 10 commands (ruff, pytest with 196 test files, tsc, node
tests, vite builds).

## Open calls

- Which Omiryn branch gets its 3 project files: `main` is suggested
- CI needs GitHub Actions turned on for each project
- Limits: the kit does not fix a wrong product idea, and it is only as good as
  the tests in each project
