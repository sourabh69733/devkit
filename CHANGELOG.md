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

### Changed

- README: what is built now, the layout, how a project adopts the templates.
