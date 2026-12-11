# devkit

A small shared kit that helps AI agents write high quality code and ship it fast.
It is built as a Claude Code plugin, so every project can use the same kit.

Status: phase 1 of 6 (the base) is built on the kit side. The agents,
commands, hooks and release come in later phases. See
[docs/plan.md](docs/plan.md) and [CHANGELOG.md](CHANGELOG.md).

Ideas for later: [one top brain, one manager per project](docs/ideas/brain-and-managers.md).

## The flow

Every feature traces from a real need to a number read after release:
need, target number, bet, roadmap item, build, release, reading.
The rule: no trace, no build.

| Step | Who | Output |
|---|---|---|
| 1. Roadmap | you, with the architect agent (`/roadmap`) | needs with target numbers, roadmap items tied to them |
| 2. Spec | planner agent (read only) | half-page spec with pass/fail checks, naming its need |
| 3. Build | main session | tests first, then code, small commits |
| 4. Check | `scripts/check.sh` in the project | one command: lint, types, tests, build |
| 5. Review | reviewer and security agents, fresh context | they see only the diff and the spec |
| 6. Release | `/release` | check, version bump, changelog, tag, deploy, smoke test |
| 7. Reading | `/reading`, 7 days later | did the number move? keep, change or remove |

Steps 2 to 5 run as one command: `/feature`.
Every bug found in review, CI or production becomes a test or a one-line rule
in the project's `docs/lessons.md`.

## What lives where

Shared, in this repo:

- 4 agents: architect, planner, reviewer, security (later)
- 4 commands: `/roadmap`, `/feature`, `/release`, `/reading` (later)
- 2 hooks: block edits to protected files, fast check when the agent stops (later)
- Templates for the project files below (built for the first three)

In each project that uses the kit:

- `CLAUDE.md`: that project's rules
- `scripts/check.sh`: that project's own lint, test and build commands
- `docs/lessons.md`: that project's mistakes
- `docs/vision.md`, `docs/needs.md`, `docs/architecture.md`, `docs/roadmap.md`:
  why, for whom, how, in what order (from phase 3)
- Optional: `scripts/deploy.sh` and `scripts/smoke.sh`, used by `/release`

The kit assumes one thing about a project: `scripts/check.sh` exists and
returns pass or fail. That is what lets one kit work for any language.
The exact rules are in [docs/gate-contract.md](docs/gate-contract.md).

## What is built now

| Path | What it is |
|---|---|
| `.claude-plugin/plugin.json` | The plugin manifest |
| `docs/gate-contract.md` | The `scripts/check.sh` contract |
| `templates/` | The 3 project files, in the folders they land in |
| `scripts/check.sh` | devkit's own gate, built from the template |
| `tests/run.sh` | Tests for the template gate |

```text
devkit/
  .claude-plugin/plugin.json
  docs/
    gate-contract.md
    plan.md, plan.html
  scripts/check.sh
  templates/
    CLAUDE.md
    scripts/check.sh
    docs/lessons.md
  tests/run.sh
```

## Use it in a project

From the project's root, with `DEVKIT` set to where this repo lives:

```bash
DEVKIT=/path/to/devkit
mkdir -p scripts docs
cp -n "$DEVKIT/templates/CLAUDE.md" CLAUDE.md
cp -n "$DEVKIT/templates/scripts/check.sh" scripts/check.sh
cp -n "$DEVKIT/templates/docs/lessons.md" docs/lessons.md
chmod +x scripts/check.sh
```

`cp -n` never overwrites a file the project already has. Then:

1. In `scripts/check.sh`, fill in the four stage functions: lint, types,
   tests, build. A stage left as it is reports `SKIP`. For a stage with
   several commands, use the `step`, `finish` and `changed` helpers shown at
   the top of the file.
2. In `CLAUDE.md`, fill every `<...>` blank.
3. In `docs/lessons.md`, delete the example entry when the first real one lands.
4. Run `scripts/check.sh` until the last line is `check: RESULT PASS (full)`.

## Check devkit itself

```bash
scripts/check.sh
```

```bash
scripts/check.sh --fast
```

To also check work already committed on this branch:

```bash
scripts/check.sh --since main
```

It runs `bash -n` on every shell script (and `shellcheck` if installed),
checks `plugin.json`, runs `tests/run.sh`, and runs `claude plugin validate .`
if the `claude` CLI is on PATH. It installs nothing.
