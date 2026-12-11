# devkit

A small shared kit that helps AI agents write high quality code and ship it fast.
It is built as a Claude Code plugin, so every project can use the same kit.

Status: phase 1 (the base) is built. The agents, commands, hooks and release
come in later phases. See [docs/plan.md](docs/plan.md) and
[CHANGELOG.md](CHANGELOG.md).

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

- 3 agents: planner, reviewer, security (later)
- 2 commands: `/feature` and `/release` (later)
- Hooks: format on edit, block `.env` edits, fast check when the agent stops (later)
- Templates for the 3 project files below (built)

In each project that uses the kit:

- `CLAUDE.md`: that project's rules
- `scripts/check.sh`: that project's own lint, test and build commands
- `docs/lessons.md`: that project's mistakes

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
   tests, build. A stage left as it is reports `SKIP`.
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

It runs `bash -n` on every shell script (and `shellcheck` if installed),
checks `plugin.json`, runs `tests/run.sh`, and runs `claude plugin validate .`
if the `claude` CLI is on PATH. It installs nothing.
