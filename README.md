# devkit

A small shared kit that helps AI agents write high quality code and ship it fast.
It is built as a Claude Code plugin, so every project can use the same kit.

Status: plan only. Nothing is built yet. See [docs/plan.md](docs/plan.md).

Ideas for later: [one top brain, one manager per project](docs/ideas/brain-and-managers.md).

## The flow

| Step | Who | Output |
|---|---|---|
| 1. Spec | planner agent (read only) | half-page spec with pass/fail checks |
| 2. Build | main session | tests first, then code, small commits |
| 3. Check | `scripts/check.sh` in the project | one command: lint, types, tests, build |
| 4. Review | reviewer and security agents, fresh context | they see only the diff and the spec |
| 5. Release | `/release` | check, version bump, changelog, tag, deploy, smoke test |

After each release, every bug found in review or in production becomes a test
or a one-line rule in the project's `docs/lessons.md`.

## What lives where

Shared, in this repo:

- 3 agents: planner, reviewer, security
- 2 commands: `/feature` and `/release`
- Hooks: format on edit, block `.env` edits, fast check when the agent stops
- Templates for the 3 project files below

In each project that uses the kit:

- `CLAUDE.md`: that project's rules
- `scripts/check.sh`: that project's own lint, test and build commands
- `docs/lessons.md`: that project's mistakes

The kit assumes one thing about a project: `scripts/check.sh` exists and
returns pass or fail. That is what lets one kit work for any language.
