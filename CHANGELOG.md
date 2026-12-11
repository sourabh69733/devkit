# Changelog

All notable changes to devkit are listed here.
Versions follow [Semantic Versioning](https://semver.org/).

## Unreleased

### Added

- Repo basics: `.gitignore` and this changelog.
- Plugin manifest `.claude-plugin/plugin.json` (name `devkit`, version `0.1.0`).
- The gate contract for `scripts/check.sh`: `docs/gate-contract.md`.
- Template gate `templates/scripts/check.sh`: four stages to fill in, full and fast modes, bash 3.2 safe.
- Templates `templates/CLAUDE.md` (project rules) and `templates/docs/lessons.md` (past mistakes).
- Tests for the template gate: `tests/run.sh`, plain bash and git.
- devkit's own gate `scripts/check.sh`, built from the template: lint, types, tests, build.
- Gate option `--since <ref>`: a fast check that also sees files changed in commits since the merge base of `<ref>` and HEAD.
- Gate helpers in the template: `step` (run a command, note a failure, go on), `finish` (end a stage that uses steps), `changed` (does a change match these paths?).

### Changed

- Gate contract: `--since <ref>`, and why fast mode must see committed work.
- `docs/plan.md` is now a short summary of the current `docs/plan.html`: 6 phases, 4 agents, 4 commands, 2 hooks, the trace.
- devkit's own lint stage uses `step`, so one run lists every script that fails.
- Gate contract: the template helpers, and a new "Changes after first adoption" section.
- README: what is built now, the layout, how a project adopts the templates.
- README: the flow table and "what lives where" match the 6-phase plan; "format on edit" is dropped.
