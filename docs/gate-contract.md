# The gate contract

Every project that uses devkit has one gate: `scripts/check.sh`.
People, hooks, kit commands and CI all call it the same way.
The kit knows nothing about a project's language. It only relies on this contract.

## How to call it

| Command | Mode | Stages run | Time target |
|---|---|---|---|
| `scripts/check.sh` | full | lint, types, tests, build | under 10 minutes |
| `scripts/check.sh --fast` | fast | lint, types, tests on the changed files; build is skipped | under 1 minute |
| `scripts/check.sh --since <ref>` | fast | as `--fast`, and the changed files also hold work committed since `<ref>` | under 1 minute |
| `scripts/check.sh --help` | | none, prints usage | |

The usage text it prints:

```text
Usage: scripts/check.sh [--fast | --since <ref>]

  (no flag)      full check: lint, types, tests, build
  --fast         fast check: lint, types, tests on changed files; build skipped
                 (changed: staged, unstaged and untracked files)
  --since <ref>  fast check that also counts files changed in commits since
                 the merge base of <ref> and HEAD
  -h, --help     show this help

Exit code: 0 pass, 1 fail, 2 usage error.
```

- It needs no arguments.
- It works from any current directory. It finds the project root by its own
  place: the folder above `scripts/`.
- It never edits files. No auto-fix, no formatting on the fly.
- The time targets are targets, not promises. Measure them per project.

## Stages

Four stages, with fixed names, always in this order:

1. `lint`
2. `types`
3. `tests`
4. `build`

Each stage ends as one of:

- `PASS`: it ran and every command in it passed.
- `FAIL`: it ran and a command in it failed.
- `SKIP`: it did not run. Either the project has not set it up, the stage
  decided there was nothing to check, or fast mode skips it (build).

The gate runs every stage even after one fails, so one run shows every problem.

## Fast mode and changed files

Fast mode works out the changed files from git: staged, unstaged and untracked
(ignored files are left out). Deleted files are left out, since there is
nothing to check. Paths are relative to the project root.

Each stage gets that list and decides what "the changed areas" means for it.
For example, lint only the changed files, but run the type checker on the whole
project.

Outside a git repo, or with no changed files, the list is empty. A stage may
then check everything, check nothing and report `SKIP`, or anything in between.

Plain `--fast` does not see changes that are already committed. Work is
committed in small steps, so a hook or a command that runs at the end of a
piece of work uses `--since <ref>`, for example `--since main`. The list then
also holds every file changed in commits between the merge base of `<ref>` and
HEAD. Deleted files are still left out, and the list stays sorted and unique.

`--since` with no value, or with a ref git cannot find, is a usage error: exit
2 and no stage runs. Outside a git repo, `--since` acts like `--fast` there.

## Output

A stage's own output goes to the terminal as it runs. After the last stage the
gate prints a summary, one line per stage, then a result line, and nothing
after it:

```text
check: lint PASS 2s
check: types PASS 5s
check: tests FAIL 31s
check: build SKIP 0s
check: RESULT FAIL (full)
```

- Stage line: `check: <stage> <PASS|FAIL|SKIP> <seconds>s`, seconds as a whole number.
- Last line: `check: RESULT <PASS|FAIL> (<full|fast>)`.
- Only these lines start with `check: `, so a person, a hook or an agent can
  grep for them.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | RESULT PASS |
| 1 | RESULT FAIL |
| 2 | Usage error: an unknown flag, or `--since` with no ref or a ref git cannot find. No stage runs and no summary is printed |

## When the result is PASS

The result is `FAIL` when any stage failed. It is also `FAIL` in full mode when
no stage passed (all four are `SKIP`).

## Changes from the first draft

The first draft of this contract came with the phase 1 plan. Three changes,
each for a real problem found while building or reviewing it:

1. **A full check where nothing ran is a FAIL, not a PASS.** A project that
   copies the template and fills in nothing would otherwise get a green gate
   that checks nothing. Fast mode keeps all-`SKIP` as `PASS`, because "nothing
   changed, nothing to check" is a real answer there.
2. **A stage fails if any command in it fails, not only the last one.** A stage
   like `pytest; npm test` would otherwise pass when `pytest` fails. The
   template runs each stage with `set -e` and `pipefail` to make this true.
3. **`--since <ref>` lets fast mode see committed work.** Our commit rule has a
   worker commit in small steps while it works. By the time a stop hook or
   `/feature` runs the fast check, the work is already committed, so plain
   `--fast` would see no changed files and check nothing.

## Changes after first adoption

Omiryn was the first project to fill in the template. Its worker had to write
three helpers that every project with several commands per stage needs, so
they moved into the template. The contract itself did not change.

1. **`step` and `finish`.** Under `set -e` a stage stops at its first failing
   command, so one run did not show every problem inside a stage. `step` runs
   one command, notes a failure and goes on; the stage still ends `FAIL`.
2. **`changed`.** In fast mode each stage has to decide what a change needs,
   for example "run the web tests only when `web/` changed". `changed` answers
   that from the list the gate already has.
3. **A warning about `grep`.** Under `set -e` and `pipefail`, a `grep` with no
   match ended a stage as `FAIL` with no message. The template now says so,
   next to where a stage is filled in.

## What the template adds

`templates/scripts/check.sh` follows this contract. A project fills in four
stage functions; the rest is shared. Inside a stage:

- The current directory is the project root.
- `"$@"` holds the changed files in fast mode (`--fast` or `--since`). In full
  mode it is empty.
- `$CHECK_MODE` is `full` or `fast`.
- `skip` ends the stage as `SKIP`.
- Each stage runs in its own subshell, so a `cd` or `exit` in one stage cannot
  break the others.

Helpers for a stage with several commands. All are optional; a stage that uses
none of them works as before.

| Helper | What it does |
|---|---|
| `step CMD...` | Runs one command in its own subshell with `set -e`. A failure is printed and noted, and the stage goes on. A noted failure makes the stage `FAIL`, even if the stage never calls `finish` |
| `finish` | The last line of a stage that uses `step`: `SKIP` when no step ran, `FAIL` when one failed, else `PASS` |
| `changed PATTERN...` | True in full mode. In fast mode, true when a changed file matches one of the shell patterns, like `'*.py'` or `'web/*'` |

Use `changed` as `if changed ...; then step ...; fi`.

A `grep` that finds nothing fails the stage under `set -e` and `pipefail`. Add
`|| true` where no match is fine.

It runs on macOS's default bash 3.2 and on Linux bash.
